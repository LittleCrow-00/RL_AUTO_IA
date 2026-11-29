import json
import os
import subprocess
import sys

user = os.environ.get("KAGGLE_USERNAME", "")
key = os.environ.get("KAGGLE_KEY", "")

print(f"USERNAME set: {bool(user)}")
print(f"KEY set: {bool(key)}")

# Fill metadata id
with open("kernel-metadata.json") as f:
    m = json.load(f)
m["id"] = user + "/smb1-rl-auto"
with open("kernel-metadata.json", "w") as f:
    json.dump(m, f, indent=2)
print(f"Kernel id: {m['id']}")

# Test auth
r = subprocess.run(
    ["kaggle", "kernels", "list", "--user", user],
    capture_output=True,
    text=True,
)
print(f"AUTH RC: {r.returncode}")
if r.stdout:
    for line in r.stdout.splitlines()[:10]:
        print(f"  OUT: {line}")
if r.stderr:
    for line in r.stderr.splitlines()[:10]:
        print(f"  ERR: {line}")
        print(f"::error::AUTH: {line}")

# Push
r = subprocess.run(
    ["kaggle", "kernels", "push", "-p", "."],
    capture_output=True,
    text=True,
)
print(f"PUSH RC: {r.returncode}")
if r.stdout:
    for line in r.stdout.splitlines():
        print(f"  OUT: {line}")
        print(f"::error::PUSH_OUT: {line}")
if r.stderr:
    for line in r.stderr.splitlines():
        print(f"  ERR: {line}")
        print(f"::error::PUSH_ERR: {line}")

if r.returncode == 0:
    # Execute
    r2 = subprocess.run(
        ["kaggle", "kernels", "execute", m["id"]],
        capture_output=True,
        text=True,
    )
    print(f"EXEC RC: {r2.returncode}")
    if r2.stdout:
        for line in r2.stdout.splitlines():
            print(f"  OUT: {line}")
    if r2.stderr:
        for line in r2.stderr.splitlines():
            print(f"  ERR: {line}")
            print(f"::error::EXEC_ERR: {line}")

sys.exit(r.returncode)
