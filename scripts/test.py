import re
import select
import subprocess
import tempfile
import time
from pathlib import Path

# Split the success marker so terminal echo cannot pass the check.
PROBE = (
    b'test "$(cat /etc/motd)" = "Assay Linux" && '
    b'. /etc/os-release && '
    b'test "$NAME:$PRETTY_NAME:$ID:$ID_LIKE:$(uname -n)" = '
    b'"Assay Linux:Assay Linux:assay:arch:assay" '
    b"&& echo ASSAY-''PASS || echo ASSAY-''FAIL\r"
)


def check(mode, directory):
    capture = Path(directory) / 'screen.ppm'
    with subprocess.Popen(['bash', 'scripts/run.sh', mode],
                          stdin=subprocess.PIPE, stdout=subprocess.PIPE, bufsize=0) as vm:
        try:
            deadline = time.monotonic() + 150
            output = b''
            sent = False
            while time.monotonic() < deadline:
                if not select.select([vm.stdout], [], [], 1)[0]:
                    continue
                data = vm.stdout.read(8192)
                if not data:
                    raise RuntimeError(f'{mode} exited before verification')
                output += data
                if not sent and b'@assay' in output and b'\x1b[?2004h' in output:
                    plain = re.sub(rb'\x1b\[[0-9;?]*[a-zA-Z]', b'', output)
                    if b'@@@@@@@@@@@' not in plain or not re.search(rb'OS:\s+Assay Linux', plain):
                        raise RuntimeError(f'{mode} Fastfetch branding missing')
                    vm.stdin.write(PROBE)
                    sent = True
                if b'ASSAY-FAIL' in output:
                    raise RuntimeError(f'{mode} identity mismatch')
                if sent and b'ASSAY-PASS' in output:
                    time.sleep(2)
                    vm.stdin.write(b'\x01c')
                    time.sleep(.5)
                    vm.stdin.write(f'screendump {capture}\r'.encode())
                    time.sleep(2)
                    Path(f'out/{mode}.ppm').write_bytes(capture.read_bytes())
                    print(mode, 'passed', flush=True)
                    return
            raise TimeoutError(mode)
        finally:
            vm.kill()
            Path(f'out/{mode}.log').write_bytes(output)


for firmware in ('bios', 'uefi'):
    with tempfile.TemporaryDirectory() as temp:
        check(firmware, temp)
