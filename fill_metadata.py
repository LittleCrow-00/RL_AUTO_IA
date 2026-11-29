import json
import os

with open("kernel-metadata.json") as f:
    m = json.load(f)

m["id"] = os.environ["KAGGLE_USERNAME"] + "/smb1-rl-auto"

with open("kernel-metadata.json", "w") as f:
    json.dump(m, f, indent=2)

print("ID:", m["id"])
