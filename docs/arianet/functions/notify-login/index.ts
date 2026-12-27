declare const Deno: {
  env: { get(name: string): string | undefined };
  serve(handler: (req: Request) => Promise<Response> | Response): void;
};

const APP_NAME = "✨ قلمرو واژگان ✨";
const EVENT = "login";
const TIMEOUT_MS = 8000;

type Channel = "email" | "sms";

interface Provider {
  channel: Channel;
  name: string;
  kind: string;
  enabled: boolean;
  endpoint: string;
  method: string;
  headers: Record<string, string>;
  body_template: Record<string, unknown>;
  secret_name: string;
  template_id: string;
}

interface Delivery {
  channel: Channel;
  provider: string;
  status: "sent" | "skipped" | "failed";
  detail: string;
}

function claims(req: Request): Record<string, unknown> | null {
  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const payload = token.split(".")[1];
  if (!payload) return null;
  try {
    const json = atob(payload.replace(/-/g, "+").replace(/_/g, "/"));
    return JSON.parse(
      new TextDecoder().decode(Uint8Array.from(json, (c) => c.charCodeAt(0))),
    );
  } catch {
    return null;
  }
}

function render(value: unknown, vars: Record<string, string>): unknown {
  if (typeof value === "string") {
    return value.replace(/\{\{(\w+)\}\}/g, (_, key: string) => vars[key] ?? "");
  }
  if (Array.isArray(value)) return value.map((item) => render(item, vars));
  if (value && typeof value === "object") {
    return Object.fromEntries(
      Object.entries(value as Record<string, unknown>).map(([k, v]) => [
        k,
        render(v, vars),
      ]),
    );
  }
  return value;
}

async function sendGenericHttp(
  provider: Provider,
  vars: Record<string, string>,
): Promise<void> {
  const endpoint = render(provider.endpoint, vars) as string;
  if (!endpoint) throw new Error("provider endpoint not configured");
  const headers: Record<string, string> = {
    "Content-Type": "application/json",
    ...(render(provider.headers, vars) as Record<string, string>),
  };
  const secret = provider.secret_name
    ? Deno.env.get(provider.secret_name)
    : "";
  if (secret) headers["Authorization"] = `Bearer ${secret}`;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), TIMEOUT_MS);
  try {
    const response = await fetch(endpoint, {
      method: provider.method || "POST",
      headers,
      body: JSON.stringify(render(provider.body_template, vars)),
      signal: controller.signal,
    });
    if (!response.ok) throw new Error(`provider HTTP ${response.status}`);
  } finally {
    clearTimeout(timer);
  }
}

async function sendArianetSms(
  provider: Provider,
  vars: Record<string, string>,
): Promise<void> {
  const token = provider.secret_name
    ? Deno.env.get(provider.secret_name)
    : "";
  if (!token) throw new Error("sms token not configured");
  const response = await fetch(
    "https://api.ariaservice.net/sms/v1/verify/lookup",
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${token}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        receptor: vars["to"],
        template: provider.template_id || "ready.otp",
        tokens: { message: vars["short_message"].slice(0, 40) },
      }),
    },
  );
  if (!response.ok) throw new Error(`arianet sms HTTP ${response.status}`);
}

async function sendPlatformOtp(
  provider: Provider,
  vars: Record<string, string>,
): Promise<void> {
  const baseUrl = Deno.env.get("ARIANET_BAAS_URL");
  const anonKey = Deno.env.get("ARIANET_BAAS_ANON_KEY");
  if (!baseUrl || !anonKey) throw new Error("platform auth unavailable");
  const body =
    provider.channel === "sms"
      ? { phone: vars["to"] }
      : { email: vars["to"], create_user: false };
  const response = await fetch(`${baseUrl}/auth/v1/otp`, {
    method: "POST",
    headers: { apikey: anonKey, "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });
  if (response.status === 429) throw new Error("rate_limited");
  if (!response.ok) throw new Error(`platform otp HTTP ${response.status}`);
}

async function dispatch(
  provider: Provider | undefined,
  channel: Channel,
  vars: Record<string, string>,
): Promise<Delivery> {
  if (!vars["to"]) {
    return {
      channel,
      provider: "none",
      status: "skipped",
      detail: "no destination on account",
    };
  }
  if (!provider || !provider.enabled) {
    return {
      channel,
      provider: provider?.name ?? "none",
      status: "skipped",
      detail: "no enabled provider",
    };
  }
  try {
    if (provider.kind === "generic_http") {
      await sendGenericHttp(provider, vars);
    } else if (provider.kind === "arianet_sms") {
      await sendArianetSms(provider, vars);
    } else if (provider.kind === "platform_otp") {
      await sendPlatformOtp(provider, vars);
    } else {
      throw new Error(`unsupported provider kind: ${provider.kind}`);
    }
    return { channel, provider: provider.name, status: "sent", detail: "" };
  } catch (error) {
    const detail = String(error).slice(0, 300);
    return {
      channel,
      provider: provider.name,
      status: detail.includes("rate_limited") ? "skipped" : "failed",
      detail,
    };
  }
}

Deno.serve(async (req: Request): Promise<Response> => {
  const user = claims(req);
  if (user?.role !== "authenticated" || user["is_anonymous"] === true) {
    return Response.json({ error: "sign in first" }, { status: 401 });
  }
  const userId = String(user["sub"] ?? "");
  const baseUrl = Deno.env.get("ARIANET_BAAS_URL");
  const serviceKey = Deno.env.get("ARIANET_BAAS_SERVICE_ROLE_KEY");
  if (!baseUrl || !serviceKey) {
    return Response.json(
      { error: "server configuration missing" },
      { status: 503 },
    );
  }
  const headers = {
    apikey: serviceKey,
    Authorization: `Bearer ${serviceKey}`,
    "Content-Type": "application/json",
  };

  const eventRes = await fetch(
    `${baseUrl}/rest/v1/notification_events?event=eq.${EVENT}&enabled=eq.true&select=channels`,
    { headers },
  );
  const eventRows = await eventRes.json().catch(() => []);
  const channels: Channel[] = (eventRows[0]?.channels ?? ["email", "sms"]).filter(
    (channel: string) => channel === "email" || channel === "sms",
  );

  const providerRes = await fetch(
    `${baseUrl}/rest/v1/notification_providers?enabled=eq.true&select=*&order=priority.asc`,
    { headers },
  );
  const providers: Provider[] = await providerRes.json().catch(() => []);

  const shortMessage = `ورود به ${APP_NAME}`;
  const subject = shortMessage;
  const message =
    `ورود جدید به ${APP_NAME} انجام شد. اگر این شما بودید، نیازی به اقدامی نیست.\n` +
    `New sign-in to ${APP_NAME}. If this was you, no action is needed.`;

  const varsBase: Record<string, string> = {
    subject,
    message,
    short_message: shortMessage,
    app_name: APP_NAME,
    event: EVENT,
    user_id: userId,
    email: String(user["email"] ?? ""),
    phone: String(user["phone"] ?? ""),
  };

  const results = await Promise.all(
    channels.map(async (channel) => {
      const target = channel === "email" ? varsBase["email"] : varsBase["phone"];
      const provider = providers.find((item) => item.channel === channel);
      const result = await dispatch(provider, channel, {
        ...varsBase,
        to: target,
      });
      await fetch(`${baseUrl}/rest/v1/notification_deliveries`, {
        method: "POST",
        headers: { ...headers, Prefer: "return=minimal" },
        body: JSON.stringify({
          user_id: userId,
          event: EVENT,
          channel: result.channel,
          provider: result.provider,
          status: result.status,
          detail: result.detail,
        }),
      }).catch(() => undefined);
      return result;
    }),
  );

  return Response.json({ event: EVENT, results });
});
