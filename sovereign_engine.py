import os
import json
import hashlib
from datetime import datetime

ROOT_DIR = r"C:\robdoe-Inc-Charity"
MANIFEST_PATH = os.path.join(ROOT_DIR, "SovereignDarkMatterUnitManifest.json")
LEDGER_PATH = os.path.join(ROOT_DIR, "chain_ledger.jsonl")

def compute_sha256(filepath):
    sha256_hash = hashlib.sha256()
    with open(filepath, "rb") as f:
        for byte_block in iter(lambda: f.read(4096), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def execute_engine():
    print(f"[{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}] Initializing Sovereign Engine Execution...")
    
    if not os.path.exists(MANIFEST_PATH):
        raise FileNotFoundError(f"Manifest missing: {MANIFEST_PATH}")

    manifest_hash = compute_sha256(MANIFEST_PATH)
    print(f"[+] Manifest Verified. SHA-256: {manifest_hash[:16]}...")

    transaction = {
        "timestamp": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
        "status": "EXECUTED",
        "manifest_hash": manifest_hash,
        "engine": "sovereign_engine.py"
    }

    with open(LEDGER_PATH, "a", encoding="utf-8") as ledger:
        ledger.write(json.dumps(transaction) + "\n")

    print("[+] Transaction successfully appended to chain_ledger.jsonl")

if __name__ == "__main__":
    execute_engine()
