# Release process

GitHub release packaging is automated. Steam Workshop publication is deliberately
manual and must update the existing item, `3747661184`. The GitHub workflow does
not authenticate to Steam and does not claim that a Workshop update succeeded.

## 1. Prepare and verify the source release

1. Update `version` in `modinfo.lua` and add matching entries to `CHANGELOG.md`
   and `STEAM_WORKSHOP.md`.
2. Open and merge a pull request only after CI passes. CI runs the Lua 5.1
   regression suite, builds the package, verifies its allowlist, and uploads a
   short-lived artifact for inspection.
3. Tag the merged commit and push the tag:

   ```bash
   git tag -a v1.8.1 -m "Loyal Critters 1.8.1"
   git push origin v1.8.1
   ```

4. The Release workflow checks that the tag matches `modinfo.lua`, reruns the
   tests, and creates `loyal-critters-1.8.1.zip` plus its SHA-256 checksum in a
   GitHub Release.
5. Download the archive and checksum from GitHub. Verify the checksum before
   publishing:

   ```bash
   shasum -a 256 -c loyal-critters-1.8.1.zip.sha256
   unzip -Z1 loyal-critters-1.8.1.zip
   ```

The archive is built from an explicit allowlist. It contains only the runtime Lua
files, icon assets, license, and third-party notice. It never copies `dist/`,
tests, repository metadata, previews, or any `mod.manifest`/`*.manifest` file.

## 2. Publish to the existing Workshop item

Do not create a new Workshop item. In the uploader configuration, keep:

- App ID: `322330` (Don't Starve Together)
- Published file ID: `3747661184`
- Content folder: the extracted `loyal-critters-1.8.1` directory (the directory
  that directly contains `modinfo.lua`)
- Preview: the repository's `workshop_preview.png`
- Title, description, visibility, and credits: preserve the existing values;
  use `STEAM_WORKSHOP.md` for the updated version line and change notes

The preferred DST path is Steam Library > Tools > Don't Starve Mod Tools > Mod
Upload Machine. Select the Don't Starve Together target, choose the existing
item `3747661184` (Modify, not Create), point it at the extracted content folder,
copy the version/description/change notes from `STEAM_WORKSHOP.md`, and update it.

As an alternative, SteamCMD accepts Valve's Workshop build VDF format. Keep the
VDF outside the content folder and make `publishedfileid` exactly `3747661184`:

```text
"workshopitem"
{
    "appid"            "322330"
    "publishedfileid"  "3747661184"
    "contentfolder"    "/absolute/path/to/loyal-critters-1.8.1"
    "previewfile"      "/absolute/path/to/repository/workshop_preview.png"
    "visibility"       "0"
    "title"            "Loyal Critters"
    "description"      "Paste the Description section from STEAM_WORKSHOP.md"
    "changenote"       "1.8.1: clean package rebuild; no gameplay changes"
}
```

Then run:

```bash
steamcmd +login YOUR_STEAM_ACCOUNT \
  +workshop_build_item /absolute/path/to/loyal-critters-1.8.1.vdf \
  +quit
```

Confirm the uploader reports success for published file ID `3747661184`. Steam
Guard or account confirmation may still be required. Do not copy an existing
Workshop download into the content folder: Steam/DST may have generated a local
`mod.manifest` there.

## 3. Verify the Workshop download

Publication is not complete until a clean subscriber download is verified.

1. Record the Workshop page's update timestamp and change notes.
2. On a clean test installation, unsubscribe from item `3747661184`, close DST,
   and let Steam remove the old download. If a stale directory remains, remove
   only `steamapps/workshop/content/322330/3747661184` after preserving any logs
   needed for diagnosis.
3. Subscribe again and wait for Steam's download to finish.
4. Open the downloaded `modinfo.lua` and confirm `version = "1.8.1"`.
5. Launch DST, enable Loyal Critters, and confirm there is no update prompt.
   Restart Steam and DST once and check again.
6. Confirm `workshop_log.txt` reports a successful download and `content_log.txt`
   does not repeatedly validate the item with zero changed files while DST still
   asks for an update.

A `mod.manifest` generated locally after download is not proof that it was in the
release archive. Never move that generated file back into release staging.

Only after these checks should README status be changed to say that 1.8.1 was
published and verified on Steam Workshop.
