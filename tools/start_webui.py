#!/usr/bin/env python3
"""tools/start_webui.py
Robust launcher for GPT-SoVITS WebUI.

Starts the bundled runtime python in a detached process using PowerShell
Start-Process (encoded command to avoid quoting issues), parses the PID
and writes it to "%USERPROFILE%\Desktop\仿声\webui.pid".

Usage: python tools/start_webui.py [v2]
"""
import os
import sys
import subprocess
import base64


def start_webui(version='v2'):
    repo_root = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
    python_path = os.path.join(repo_root, 'runtime', 'python.exe')
    # Build PowerShell Start-Process command
    args = ['-u', 'webui.py', version]
    arglist = ','.join("'{}'".format(a) for a in args)
    ps_cmd = f"$p = Start-Process -FilePath '{python_path}' -ArgumentList {arglist} -WorkingDirectory '{repo_root}' -PassThru; $p.Id"
    enc = base64.b64encode(ps_cmd.encode('utf-16-le')).decode('ascii')
    try:
        proc = subprocess.run(['powershell', '-NoProfile', '-EncodedCommand', enc], capture_output=True, text=True)
    except Exception as e:
        print('ERROR: failed to invoke PowerShell Start-Process:', e, file=sys.stderr)
        return 2

    stdout = proc.stdout or ''
    stderr = proc.stderr or ''

    pid = None
    for line in stdout.splitlines():
        line = line.strip()
        if line.isdigit():
            pid = int(line)
            break

    pidfile = os.path.join(os.environ.get('USERPROFILE', os.path.expanduser('~')), 'Desktop', '仿声', 'webui.pid')
    os.makedirs(os.path.dirname(pidfile), exist_ok=True)

    if pid:
        try:
            with open(pidfile, 'w', encoding='ascii') as f:
                f.write(str(pid))
        except Exception:
            # fallback to default encoding if ascii fails
            with open(pidfile, 'w') as f:
                f.write(str(pid))
        print('Started PID', pid, '->', pidfile)
        return 0
    else:
        print('Failed to parse PID. PowerShell stdout:\n', stdout, file=sys.stderr)
        if stderr:
            print('PowerShell stderr:\n', stderr, file=sys.stderr)
        return 3


def main():
    version = sys.argv[1] if len(sys.argv) > 1 else 'v2'
    rc = start_webui(version)
    sys.exit(rc)


if __name__ == '__main__':
    main()
