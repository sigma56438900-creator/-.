#!/usr/bin/env python3
"""Generate a GLB through Microsoft's official TRELLIS.2 Hugging Face Space."""
from __future__ import annotations
import argparse, json, mimetypes, os, pathlib, uuid
import requests

BASE = "https://microsoft-trellis-2.hf.space"
TIMEOUT = (30, 1200)

def fail(message):
    raise SystemExit(f"ERROR: {message}")

def get_json(session, url):
    response = session.get(url, timeout=TIMEOUT)
    response.raise_for_status()
    return response.json()

def endpoint_index(config, api_name):
    matches = [item for item in config.get("dependencies", [])
               if item.get("api_name") == api_name and isinstance(item.get("id"), int)]
    if len(matches) != 1:
        available = [item.get("api_name") for item in config.get("dependencies", []) if item.get("api_name")]
        fail(f"Could not uniquely resolve {api_name!r}. Available endpoints: {available}")
    return matches[0]["id"]

def wait_for_result(session, api_name, fn_index, data, session_hash):
    response = session.post(
        f"{BASE}/gradio_api/queue/join",
        json={"data": data, "fn_index": fn_index, "session_hash": session_hash},
        timeout=TIMEOUT,
    )
    response.raise_for_status()
    stream_url = f"{BASE}/gradio_api/queue/data?session_hash={session_hash}"
    with session.get(stream_url, stream=True, timeout=TIMEOUT) as stream:
        stream.raise_for_status()
        event_name = ""
        for raw_line in stream.iter_lines(decode_unicode=True):
            if not raw_line:
                continue
            line = raw_line.strip()
            if line.startswith("event:"):
                event_name = line.partition(":")[2].strip()
            elif line.startswith("data:"):
                try:
                    payload = json.loads(line.partition(":")[2].strip())
                except json.JSONDecodeError:
                    continue
                if event_name in ("error", "queue_error"):
                    fail(f"TRELLIS.2 {api_name} failed: {payload}")
                if event_name in ("complete", "completed"):
                    if isinstance(payload, dict) and payload.get("success") is False:
                        fail(f"TRELLIS.2 {api_name} failed: {payload}")
                    return payload
                if isinstance(payload, dict) and payload.get("msg") == "process_completed":
                    if payload.get("success") is False:
                        fail(f"TRELLIS.2 {api_name} failed: {payload}")
                    return payload.get("output", payload)
    fail(f"TRELLIS.2 {api_name} stream ended without completion")

def first_file_data(value):
    if isinstance(value, dict):
        if value.get("url") or value.get("path"):
            return value
        for child in value.values():
            found = first_file_data(child)
            if found:
                return found
    elif isinstance(value, list):
        for child in value:
            found = first_file_data(child)
            if found:
                return found
    return None

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", required=True)
    parser.add_argument("--resolution", choices=("512", "1024", "1536"), default="1024")
    parser.add_argument("--output", default="build/trellis-output/model.glb")
    args = parser.parse_args()
    token = os.environ.get("HF_TOKEN", "").strip()
    if not token:
        fail("HF_TOKEN is missing. Add it as a GitHub Actions repository secret.")
    image_path = pathlib.Path(args.image)
    if not image_path.is_file():
        fail(f"Input image not found: {image_path}")
    if image_path.suffix.lower() not in (".png", ".jpg", ".jpeg", ".webp"):
        fail("Use a PNG, JPG, or WebP reference image.")

    session = requests.Session()
    session.headers.update({"X-HF-Authorization": f"Bearer {token}"})
    print("Reading the official TRELLIS.2 API schema...")
    info = get_json(session, f"{BASE}/gradio_api/info")
    config = get_json(session, f"{BASE}/config")
    named = info.get("named_endpoints", {})
    for endpoint in ("/preprocess_image", "/generate_glb"):
        if endpoint not in named:
            fail(f"Expected endpoint {endpoint!r} missing. Found: {list(named)}")
    preprocess_index = endpoint_index(config, "/preprocess_image")
    generate_index = endpoint_index(config, "/generate_glb")

    mime = mimetypes.guess_type(image_path.name)[0] or "application/octet-stream"
    print(f"Uploading {image_path.name}...")
    with image_path.open("rb") as handle:
        upload = session.post(
            f"{BASE}/gradio_api/upload",
            files=[("files", (image_path.name, handle, mime))],
            timeout=TIMEOUT,
        )
    upload.raise_for_status()
    uploaded = upload.json()
    if not isinstance(uploaded, list) or not uploaded:
        fail(f"Unexpected upload response: {uploaded}")
    image_data = {"path": uploaded[0], "meta": {"_type": "gradio.FileData"}, "orig_name": image_path.name}

    session_hash = uuid.uuid4().hex
    print("Preprocessing the image with the Space's own pipeline...")
    preprocessed = wait_for_result(session, "/preprocess_image", preprocess_index, [image_data], session_hash)
    processed_file = first_file_data(preprocessed)
    if not processed_file:
        fail(f"Preprocessing returned no image file: {preprocessed}")

    # Defaults are taken from the current official Space app.py.
    generation_data = [
        processed_file, 0, args.resolution,
        7.5, 0.7, 12, 5.0,
        7.5, 0.5, 12, 3.0,
        1.0, 0.0, 12, 3.0,
        300000, 2048,
    ]
    print(f"Submitting TRELLIS.2 generation ({args.resolution})...")
    generated = wait_for_result(session, "/generate_glb", generate_index, generation_data, session_hash)
    glb_file = first_file_data(generated)
    if not glb_file:
        fail(f"Generation returned no file: {generated}")
    file_url = glb_file.get("url")
    if not file_url:
        path = glb_file.get("path")
        if not path:
            fail(f"No downloadable URL in result: {glb_file}")
        file_url = f"{BASE}/gradio_api/file={requests.utils.quote(path, safe='')}"
    if file_url.startswith("/"):
        file_url = BASE + file_url
    print("Downloading generated GLB...")
    download = session.get(file_url, timeout=TIMEOUT)
    download.raise_for_status()
    content = download.content
    if len(content) < 16 or content[:4] != b"glTF":
        fail("Downloaded output is not a valid binary GLB.")
    output_path = pathlib.Path(args.output)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_bytes(content)
    print(f"SUCCESS: {output_path} ({len(content):,} bytes)")

if __name__ == "__main__":
    try:
        main()
    except requests.RequestException as exc:
        fail(f"Network/API request failed: {exc}")
