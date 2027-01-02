import json
import plistlib
import tempfile
import unittest
import urllib.error
import zipfile
from pathlib import Path
from unittest.mock import patch
import anardoni_release as m

class ReleaseTest(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root=Path(self.temp.name)
        self.ipa=self.root/'test.ipa'
        self.receipt=self.root/'receipt.json'
        with zipfile.ZipFile(self.ipa,'w') as z:
            z.writestr('Payload/Runner.app/Info.plist',plistlib.dumps({
                'CFBundleIdentifier':m.BUNDLE,'CFBundleShortVersionString':'1.0.1','CFBundleVersion':'2'}))
            z.writestr('Payload/Runner.app/Runner',b'device-test-fixture')
    def test_exact_metadata(self):
        self.assertEqual(m.file_info(self.ipa,'1.0.1','2')['file_size'],self.ipa.stat().st_size)
        with self.assertRaises(m.ReleaseError):m.file_info(self.ipa,'1.0.0','2')
        with self.assertRaises(m.ReleaseError):m.file_info(self.ipa,'1.0.1','1')
    def test_only_approved_api_origin(self):
        for bad in ['https://evil.invalid/api/v2/developer/applications/ci','https://api.anardoni.com.evil.invalid/api/v2/developer/applications/ci','http://api.anardoni.com/api/v2/developer/applications/ci','https://api.anardoni.com:444/api/v2/developer/applications/ci','/other']:
            with self.subTest(bad=bad), self.assertRaises(m.ReleaseError):m.approved_url(bad)
        self.assertEqual(m.approved_url('/api/v2/developer/applications/ci/uploads/chunk'),m.BASE+'/uploads/chunk')
    def test_chunk_count_ready_and_idempotent_submit(self):
        calls=[]; releases=[]
        def fake(method,url,payload=None,binary=None):
            calls.append((method,url))
            if url==m.BASE+'/uploads':
                self.assertEqual(payload['total_chunks'],(self.ipa.stat().st_size+255)//256)
                return dict(upload_id='u1',chunk_endpoint=m.BASE+'/uploads/chunk')
            if url.endswith('/chunk'):
                body,mime=binary
                self.assertIn(b'resumableChunkNumber',body)
                self.assertIn(b'resumableTotalChunks',body)
                self.assertIn('multipart/form-data',mime)
                return {}
            if url.endswith('/uploads/u1'): return dict(upload_status='ready')
            if url.endswith('/releases'):
                releases.append(payload)
                if len(releases)==1: raise TimeoutError()
                return dict(version_id='v2',review_status=1)
            if url.endswith('/releases/v2'): return dict(review_status=1,review_status_name='Waiting')
            raise AssertionError(url)
        with patch.object(m,'CHUNK',256):
            result=m.submit(self.ipa,'1.0.1','2','notes',fake,self.receipt,pause=lambda _:None)
        self.assertEqual(releases[0],releases[1])
        self.assertEqual(result['review_status'],1)
        self.assertEqual(json.loads(self.receipt.read_text())['version_id'],'v2')
        self.assertEqual(sum(url.endswith('/chunk') for _,url in calls),result['total_chunks'])
    def test_failed_assembly_never_submits(self):
        calls=[]
        def fake(method,url,payload=None,binary=None):
            calls.append(url)
            if url==m.BASE+'/uploads':return dict(upload_id='u1',chunk_endpoint=m.BASE+'/uploads/chunk')
            if url.endswith('/chunk'):return {}
            return dict(upload_status='failed')
        with self.assertRaises(m.ReleaseError):m.submit(self.ipa,'1.0.1','2','notes',fake,self.receipt,pause=lambda _:None)
        self.assertNotIn(m.BASE+'/releases',calls)
    def test_untrusted_chunk_endpoint_never_sent(self):
        calls=[]
        def fake(method,url,payload=None,binary=None):
            calls.append(url)
            return dict(upload_id='u1',chunk_endpoint='https://evil.invalid/upload')
        with self.assertRaises(m.ReleaseError):m.submit(self.ipa,'1.0.1','2','notes',fake,self.receipt)
        self.assertEqual(calls,[m.BASE+'/uploads'])
    def test_http_diagnostic_without_response_leak(self):
        import io
        from contextlib import redirect_stderr
        class DummyOpener:
            def open(self, request, timeout):
                raise urllib.error.HTTPError(request.full_url, 413, "PRIVATE_BODY", {}, io.BytesIO(b"PRIVATE_BODY"))
        with patch.object(m.urllib.request, "build_opener", return_value=DummyOpener()):
            request=m.request_fn("private-token")
            with self.assertRaises(m.ReleaseError) as caught:
                request("POST",m.BASE+"/uploads",{})
            self.assertEqual(caught.exception.kind,"http")
            self.assertEqual(caught.exception.http_status,413)
            self.assertNotIn("PRIVATE_BODY",str(caught.exception))

    def test_failed_chunk_receipt_records_position(self):
        def fake(method,url,payload=None,binary=None):
            if url==m.BASE+'/uploads':return dict(upload_id='u1',chunk_endpoint=m.BASE+'/uploads/chunk')
            if url.endswith('/chunk'):
                raise m.ReleaseError("Anardoni API HTTP failure",kind="http",http_status=413)
            raise AssertionError(url)
        with patch.object(m,'CHUNK',256), self.assertRaises(m.ReleaseError):
            m.submit(self.ipa,'1.0.1','2','notes',fake,self.receipt)
        state=json.loads(self.receipt.read_text())
        self.assertEqual(state['phase'],'uploading')
        self.assertEqual(state['chunk_index'],1)
        self.assertEqual(state['chunk_size'],256)
if __name__=='__main__':unittest.main()
