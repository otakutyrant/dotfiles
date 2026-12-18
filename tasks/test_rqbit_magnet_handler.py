"""Exercise the rendered magnet-handler entrypoint against a local HTTP fixture."""

import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

TEMPLATE = (
    Path(__file__).resolve().parents[1] / "home/files/libexec/rqbit_magnet_handler.nu"
)
MAGNET = "magnet:?xt=urn:btih:0123456789abcdef0123456789abcdef01234567&dn=A%20file"
ENDPOINT = "http://127.0.0.1:3030/torrents"


class MagnetHandlerTest(unittest.TestCase):
    def test_submission_and_failures(self):
        requests = []
        response = {"status": 200, "body": b'{"id": 1}'}

        class API(BaseHTTPRequestHandler):
            def do_POST(self):
                body = self.rfile.read(int(self.headers["Content-Length"]))
                requests.append((self.path, body))
                self.send_response(response["status"])
                self.end_headers()
                self.wfile.write(response["body"])

            def log_message(self, *_args):
                pass

        with tempfile.TemporaryDirectory() as temporary:
            directory = Path(temporary)
            with ThreadingHTTPServer(("127.0.0.1", 0), API) as server:
                thread = threading.Thread(target=server.serve_forever)
                thread.start()
                try:
                    self.check_handler(
                        directory, server.server_port, requests, response
                    )
                finally:
                    server.shutdown()
                    thread.join()

    def check_handler(self, directory, port, requests, response):
        nu = shutil.which("nu")
        curl = os.environ.get("DOTFILES_TEST_CURL") or shutil.which("curl")
        self.assertIsNotNone(nu)
        self.assertIsNotNone(curl)
        commands = directory / "commands.jsonl"

        def executable(name, source):
            path = directory / name
            path.write_text(f"#!{sys.executable}\n{source}")
            path.chmod(0o700)
            return str(path)

        trace_command = (
            "import json, os, sys\n"
            "from pathlib import Path\n"
            "with open(os.environ['COMMANDS'], 'a') as log:\n"
            "    log.write(json.dumps([Path(sys.argv[0]).name] + sys.argv[1:]) + '\\n')\n"
        )
        systemctl = executable(
            "systemctl",
            trace_command + "if os.environ['START_FAILURE'] == '1':\n"
            "    print('fixture service failed', file=sys.stderr)\n"
            "    sys.exit(5)\n",
        )
        notify = executable("notify-send", trace_command)
        # Use real curl while redirecting the fixed service address to an ephemeral
        # port. Reject unexpected endpoints before making any connection.
        curl_redirect = executable(
            "curl",
            "import os, sys\n"
            f"assert sys.argv[-1] == {ENDPOINT!r}, sys.argv\n"
            f"os.execv({curl!r}, [{curl!r}, '--noproxy', '*', '--connect-to', "
            f"'127.0.0.1:3030:127.0.0.1:{port}', *sys.argv[1:]])\n",
        )

        rendered = TEMPLATE.read_text()
        for placeholder, value in {
            "@nu@": nu,
            "@curl@": curl_redirect,
            "@systemctl@": systemctl,
            "@notifySend@": notify,
        }.items():
            rendered = rendered.replace(placeholder, value)
        handler = directory / "handler.nu"
        handler.write_text(rendered)

        def invoke(start_failure=False):
            commands.write_text("")
            requests.clear()
            result = subprocess.run(
                [nu, "--no-config-file", str(handler), MAGNET],
                env={
                    "HOME": str(directory),
                    "XDG_CONFIG_HOME": str(directory),
                    "COMMANDS": str(commands),
                    "START_FAILURE": str(int(start_failure)),
                },
                capture_output=True,
                check=False,
                text=True,
                timeout=10,
            )
            trace = [json.loads(line) for line in commands.read_text().splitlines()]
            return result, trace

        def notification(urgency, message):
            return [
                "notify-send",
                "--app-name",
                "rqbit",
                "--urgency",
                urgency,
                "rqbit magnet handler",
                message,
            ]

        initial = notification("normal", "Magnet link received; adding it to rqbit.")
        start = ["systemctl", "--user", "start", "rqbit"]
        result, trace = invoke()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(requests, [("/torrents", MAGNET.encode())])
        self.assertEqual(
            trace, [initial, start, notification("normal", "Torrent added to rqbit.")]
        )

        response.update(status=400, body=b"invalid fixture magnet")
        result, trace = invoke()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("invalid fixture magnet", result.stderr)
        self.assertEqual(requests, [("/torrents", MAGNET.encode())])
        self.assertEqual(
            trace,
            [
                initial,
                start,
                notification("critical", "rqbit could not add this magnet link."),
            ],
        )

        result, trace = invoke(start_failure=True)
        self.assertEqual(result.returncode, 5, result.stderr)
        self.assertIn("fixture service failed", result.stderr)
        self.assertEqual(requests, [])
        self.assertEqual(
            trace,
            [
                initial,
                start,
                notification("critical", "Could not start the rqbit service."),
            ],
        )


if __name__ == "__main__":
    unittest.main()
