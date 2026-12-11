# TRELLIS.2 model generation for BLACK INK

This workflow calls Microsoft's official `microsoft/TRELLIS.2` Hugging Face Space. GitHub Actions orchestrates the request; inference runs on Hugging Face ZeroGPU.

## One-time setup

1. Create a Hugging Face **Read** token at https://huggingface.co/settings/tokens.
2. In this GitHub repository, open **Settings → Secrets and variables → Actions → New repository secret**.
3. Set the secret name to `HF_TOKEN` and paste the token as its value.
4. Never commit the token or paste it into source files, workflow inputs, or chat.

The Space uses the authenticated account's ZeroGPU quota. Availability and quota are controlled by Hugging Face; this workflow does not purchase credits or enable billing.

## Generate a model

1. Add a reference image to `godot/reference/` (PNG, JPG, or WebP). Use one clear subject, centered and with an uncluttered background.
2. Open **Actions → Generate 3D model with TRELLIS.2 → Run workflow**.
3. Enter the image path, for example `godot/reference/teacher.png`, and choose a resolution.
4. After a successful run, download the `BLACK-INK-TRELLIS2-GLB` artifact.

## Important limits

- This produces a static, textured GLB mesh. It does **not** create a skeleton, rig, facial rig, or animations for a character.
- The generated model is not automatically inserted into the active Godot scene. That requires a separate integration and in-game validation step.
- The normal APK workflow is unchanged and does not invoke TRELLIS.2 on every build.
- Generation is manual so routine code changes do not consume GPU quota.