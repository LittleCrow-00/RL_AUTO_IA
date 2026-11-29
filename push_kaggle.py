import json
import os
import subprocess
import sys

user = os.environ.get("KAGGLE_USERNAME", "")
token = os.environ.get("KAGGLE_API_TOKEN", "")
key = os.environ.get("KAGGLE_KEY", "")

print(f"USERNAME set: {bool(user)} -> {user}")
print(f"API_TOKEN set: {bool(token)}")
print(f"KEY set: {bool(key)}")

if not user:
    print("::error::KAGGLE_USERNAME nao configurado como secret")
if not token and not key:
    print("::error::Nenhum token de autenticacao configurado (KAGGLE_API_TOKEN ou KAGGLE_KEY)")

# Fill metadata id
with open("kernel-metadata.json") as f:
    m = json.load(f)

if user:
    m["id"] = user + "/smb1-rl-auto"
else:
    m["id"] = "claudeopus/smb1-rl-auto"

with open("kernel-metadata.json", "w") as f:
    json.dump(m, f, indent=2)
print(f"Kernel id: {m['id']}")

# Configure credentials (só necessario quando nao se usa KAGGLE_API_TOKEN como env)
os.makedirs(os.path.expanduser("~/.kaggle"), exist_ok=True)
if not token and key:
    creds = {"username": user, "key": key}
    with open(os.path.expanduser("~/.kaggle/kaggle.json"), "w") as f:
        json.dump(creds, f)
    os.chmod(os.path.expanduser("~/.kaggle/kaggle.json"), 0o600)
    print("kaggle.json escrito com USERNAME+KEY")
elif token:
    print("Usando KAGGLE_API_TOKEN como variavel de ambiente")
else:
    print("::warning::Nenhuma credencial de autenticacao configurada")

# Test auth
print("Testando autenticacao...")
r = subprocess.run(
    ["kaggle", "kernels", "list", "--user", user] if user else ["kaggle", "config", "view"],
    capture_output=True, text=True,
)
print(f"RC: {r.returncode}")
if r.stdout:
    for line in r.stdout.splitlines()[:15]:
        print(f"  OUT: {line}")
if r.stderr:
    for line in r.stderr.splitlines()[:15]:
        print(f"  ERR: {line}")
        print(f"::error::AUTH: {line}")

# Push
print("Enviando kernel...")
r = subprocess.run(["kaggle", "kernels", "push", "-p", "."], capture_output=True, text=True)
print(f"PUSH RC: {r.returncode}")
if r.stdout:
    for line in r.stdout.splitlines():
        print(f"  OUT: {line}")
        print(f"::error::PUSH_OUT: {line}")
if r.stderr:
    for line in r.stderr.splitlines():
        print(f"  ERR: {line}")
        print(f"::error::PUSH_ERR: {line}")

if r.returncode == 0 and user:
    print("Executando kernel...")
    r2 = subprocess.run(
        ["kaggle", "kernels", "execute", m["id"]],
        capture_output=True, text=True,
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
