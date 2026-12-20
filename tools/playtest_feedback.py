#!/usr/bin/env python3
"""Coordinator fallback for the private Site. Credentials arrive on hidden stdin.

Prefer the connected Site tools. This helper supports conversations where the private tool plugin has not loaded. The owner-private service route
uses the same operations; /mcp itself requires the plugin's OAuth. Never pass a
token in argv.
"""
import base64
import gzip
import hashlib
import json
from pathlib import Path
import re
import sys
import termios
import urllib.request

ORIGIN = 'https://third-shift-playtest.recentzebra512.chatgpt.site'
ROOT = Path(__file__).resolve().parents[1]


def main():
    settings = None
    if sys.stdin.isatty():
        settings = termios.tcgetattr(sys.stdin)
        hidden = settings.copy()
        hidden[3] &= ~termios.ECHO
        termios.tcsetattr(sys.stdin, termios.TCSANOW, hidden)
    print('Ready for private playtest JSON on stdin (input is hidden).', flush=True)
    try:
        args = json.loads(sys.stdin.readline())
        token = args.pop('service_token')
        def request(path, data=None):
            headers = {'OAI-Sites-Authorization': 'Bearer ' + token}
            if data is not None:
                headers['Content-Type'] = 'application/json'
            req = urllib.request.Request(ORIGIN + path, headers=headers,
                                         data=json.dumps(data).encode() if data is not None else None)
            with urllib.request.urlopen(req, timeout=45) as response:
                return response.read(), {k.lower():v for k,v in response.headers.items()}
        def rpc(name, values):
            raw, _ = request('/api/coordinator', {'name':name,'arguments':values})
            result = json.loads(raw)
            if result.get('error') or result.get('result', {}).get('isError'):
                raise RuntimeError(json.dumps(result))
            return result['result']
        action = args.pop('action')
        if action == 'probe':
            raw, _ = request('/api/playtest-build')
            build = json.loads(raw)
            assert re.fullmatch('[a-f0-9]{16}', build['build_id'])
            binary, headers = request('/game/' + build['build_id'] + '/index.wasm')
            info = {'build':build,'type':headers.get('content-type'),
                    'encoding':headers.get('content-encoding'),'bytes':len(binary),'magic':binary[:16].hex()}
            if binary.startswith(b'\x1f\x8b'):
                binary = gzip.decompress(binary)
            info['engine_sha256'] = hashlib.sha256(binary).hexdigest()
            info['matches_local_engine'] = binary == (ROOT / 'build/playtest-web/index.wasm').read_bytes()
            print(json.dumps(info), flush=True)
        elif action == 'send_test':
            assert re.fullmatch('[a-f0-9-]{36}', args['id'])
            payload = {'id':args['id'],'body':args['body'],'is_test':True,
                       'context':json.loads(Path(args['context_path']).read_text()),
                       'screenshot':base64.b64encode(Path(args['image_path']).read_bytes()).decode()}
            raw, _ = request('/api/feedback', payload)
            print(raw.decode(), flush=True)
        else:
            names = {'status':'playtest_status','list':'playtest_list_feedback',
                     'read':'playtest_read_feedback','reply':'playtest_reply'}
            if action not in names:
                raise ValueError('Unknown feedback operation')
            result = rpc(names[action], args)
            output = []
            for block in result.get('content', []):
                if block.get('type') == 'image':
                    identifier = args['message_id']
                    assert re.fullmatch('[a-f0-9-]{36}', identifier)
                    target = ROOT / 'build/feedback' / (identifier + '.png')
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_bytes(base64.b64decode(block['data'], validate=True))
                    output.append({'image_path':str(target)})
                elif block.get('type') == 'text':
                    try: output.append(json.loads(block['text']))
                    except json.JSONDecodeError: output.append({'text':block['text']})
            print(json.dumps(output), flush=True)
    finally:
        if settings is not None:
            termios.tcsetattr(sys.stdin, termios.TCSANOW, settings)


if __name__ == '__main__':
    main()
