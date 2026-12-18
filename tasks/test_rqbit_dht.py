"""Check live rqbit DHT bootstrap without touching its running server or torrent data."""

import ipaddress
import json
import re
import shlex
import socket
import subprocess
import sys
import tempfile
import time
import urllib.request
from pathlib import Path

BOOTSTRAP_NAMES = ("dht.transmissionbt.com", "dht.libtorrent.org")


def unused_port():
    with socket.socket() as listener:
        listener.bind(("127.0.0.1", 0))
        return listener.getsockname()[1]


def count_good_nodes(value):
    if isinstance(value, dict):
        return int(value.get("status") == "Good") + sum(
            count_good_nodes(child) for child in value.values()
        )
    if isinstance(value, list):
        return sum(count_good_nodes(child) for child in value)
    return 0


def successful_bootstraps(log):
    # KNOWLEDGE: The original failure was "no successful lookups" from the
    # bootstrap hosts. Good peer counts vary with the random node ID and the
    # public DHT network.
    text = re.sub(r"\x1b\[[0-9;]*m", "", log.read_text(errors="replace"))
    return {
        name
        for name in BOOTSTRAP_NAMES
        if any(
            f'bootstrap{{hostname="{name}:' in line
            and re.search(r"finished, successes = [1-9][0-9]*", line)
            for line in text.splitlines()
        )
    }


def check_dns():
    for name in BOOTSTRAP_NAMES:
        addresses = {
            item[4][0]
            for item in socket.getaddrinfo(name, None, socket.AF_INET, socket.SOCK_DGRAM)
        }
        if not addresses or any(not ipaddress.ip_address(ip).is_global for ip in addresses):
            raise RuntimeError(f"DHT bootstrap DNS returned non-public addresses for {name}: {addresses}")
        print(f"{name}: {', '.join(sorted(addresses))}", flush=True)


def check_bootstrap(service):
    args = shlex.split(service)
    assert not any(arg.startswith("--dht-bootstrap-addrs") for arg in args), (
        "rqbit must use its default named bootstrap servers"
    )
    interface = []
    if "--bind-device" in args:
        index = args.index("--bind-device")
        interface = args[index:index + 2]

    with tempfile.TemporaryDirectory(prefix="rqbit-dht-") as temporary:
        directory = Path(temporary)
        port = unused_port()
        log = directory / "rqbit.log"
        env = {
            "HOME": temporary,
            "XDG_CONFIG_HOME": str(directory / "config"),
            "XDG_CACHE_HOME": str(directory / "cache"),
            "XDG_DATA_HOME": str(directory / "data"),
            "XDG_STATE_HOME": str(directory / "state"),
            "PATH": "/run/current-system/sw/bin",
            "LANG": "C.UTF-8",
        }
        command = [
            args[0],
            "-v", "debug",
            *interface,
            "--http-api-listen-addr", f"127.0.0.1:{port}",
            "--disable-dht-persistence",
            "--disable-lsd",
            "--disable-upnp-port-forward",
            "--disable-trackers",
            "--disable-tcp-listen",
            "server", "start", "--disable-persistence", str(directory / "downloads"),
        ]
        with log.open("wb") as output:
            process = subprocess.Popen(command, env=env, stdout=output, stderr=subprocess.STDOUT)
            opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
            try:
                deadline = time.monotonic() + 60
                while time.monotonic() < deadline:
                    if process.poll() is not None:
                        raise RuntimeError("Private rqbit DHT server exited early")
                    try:
                        url = f"http://127.0.0.1:{port}/dht/table"
                        with opener.open(url, timeout=2) as response:
                            good = count_good_nodes(json.load(response))
                        if successful_bootstraps(log) == set(BOOTSTRAP_NAMES):
                            print(f"Both default bootstrap servers completed successful lookups; {good} Good nodes.", flush=True)
                            return
                    except OSError:
                        pass
                    time.sleep(5)
                raise RuntimeError("Default DHT bootstrap did not obtain successful lookups from both hosts within 60 seconds")
            except RuntimeError:
                print(log.read_text(errors="replace")[-3000:], file=sys.stderr)
                raise
            finally:
                if process.poll() is None:
                    process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()


if __name__ == "__main__":
    check_dns()
    check_bootstrap(sys.argv[1])
