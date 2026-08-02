#!/usr/bin/env bash

set -Eeuo pipefail

umask 022

readonly REPOSITORY="${CC_SWITCH_REPOSITORY:-farion1231/cc-switch}"
readonly RELEASE_API="${CC_SWITCH_RELEASE_API:-https://api.github.com/repos/${REPOSITORY}/releases/latest}"
readonly DOWNLOAD_ROOT="${CC_SWITCH_DOWNLOAD_ROOT:-/opt/geekapi-docs/downloads/cc-switch}"
readonly PUBLIC_BASE_URL="${CC_SWITCH_PUBLIC_BASE_URL:-https://docs.geekapi.cc/downloads/cc-switch}"
readonly RETENTION_HOURS="${CC_SWITCH_RETENTION_HOURS:-24}"
readonly HEALTHCHECK_ENABLED="${CC_SWITCH_HEALTHCHECK_ENABLED:-true}"
readonly LOCK_FILE="${CC_SWITCH_LOCK_FILE:-${DOWNLOAD_ROOT}/.sync.lock}"
readonly USER_AGENT="GeekApi-CC-Switch-Sync/1.0"

stage_dir=''

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

die() {
  log "ERROR: $*" >&2
  exit 1
}

cleanup() {
  if [[ -n "$stage_dir" && -d "$stage_dir" ]]; then
    rm -rf --one-file-system -- "$stage_dir"
  fi
}

trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

for command_name in awk cp curl date find flock jq mkdir mktemp mv realpath rm sed sha256sum sort stat tail touch; do
  command -v "$command_name" >/dev/null 2>&1 || die "missing required command: ${command_name}"
done

[[ "$DOWNLOAD_ROOT" == /* && "$DOWNLOAD_ROOT" != / ]] || die 'CC_SWITCH_DOWNLOAD_ROOT must be an absolute, non-root path'
NORMALIZED_DOWNLOAD_ROOT="$(realpath -m -- "$DOWNLOAD_ROOT")"
NORMALIZED_LOCK_FILE="$(realpath -m -- "$LOCK_FILE")"
readonly NORMALIZED_DOWNLOAD_ROOT NORMALIZED_LOCK_FILE
[[ "$NORMALIZED_DOWNLOAD_ROOT" == "${DOWNLOAD_ROOT%/}" ]] || die 'CC_SWITCH_DOWNLOAD_ROOT must be a normalized path without symlinks or traversal'
[[ "$PUBLIC_BASE_URL" == https://* ]] || die 'CC_SWITCH_PUBLIC_BASE_URL must use HTTPS'
[[ "$RETENTION_HOURS" =~ ^[0-9]+$ ]] || die 'CC_SWITCH_RETENTION_HOURS must be a non-negative integer'
(( RETENTION_HOURS >= 24 )) || die 'CC_SWITCH_RETENTION_HOURS must be at least 24'
[[ "$HEALTHCHECK_ENABLED" == true || "$HEALTHCHECK_ENABLED" == false ]] || die 'CC_SWITCH_HEALTHCHECK_ENABLED must be true or false'
[[ "$REPOSITORY" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || die 'CC_SWITCH_REPOSITORY is invalid'
[[ "$NORMALIZED_LOCK_FILE" == "${NORMALIZED_DOWNLOAD_ROOT}/"* ]] || die 'CC_SWITCH_LOCK_FILE must remain inside CC_SWITCH_DOWNLOAD_ROOT'

mkdir -p -- "$DOWNLOAD_ROOT"
exec 9>"$NORMALIZED_LOCK_FILE"
if ! flock -n 9; then
  log 'another synchronization is already running; exiting'
  exit 0
fi

stage_dir="$(mktemp -d "${DOWNLOAD_ROOT}/.stage.XXXXXX")"

curl_args=(
  --fail
  --silent
  --show-error
  --location
  --retry 2
  --retry-all-errors
  --retry-max-time 300
  --connect-timeout 15
  --max-time 300
  --header 'Accept: application/vnd.github+json'
  --header 'X-GitHub-Api-Version: 2022-11-28'
  --header "User-Agent: ${USER_AGENT}"
)

log "checking ${REPOSITORY} latest stable release"
release_json="$(curl "${curl_args[@]}" "$RELEASE_API")"

tag="$(jq -er '
  if .draft == false and .prerelease == false and (.tag_name | test("^v[0-9]+\\.[0-9]+\\.[0-9]+$"))
  then .tag_name
  else error("latest release is not a stable semantic version")
  end
' <<<"$release_json")"
release_id="$(jq -er '.id | select(type == "number" and . > 0)' <<<"$release_json")"
published_at="$(jq -er '.published_at | select(type == "string" and length > 0)' <<<"$release_json")"
release_url="$(jq -er '.html_url | select(type == "string" and startswith("https://github.com/"))' <<<"$release_json")"
[[ "$release_url" == "https://github.com/${REPOSITORY}/releases/tag/${tag}" ]] || die 'unexpected release URL'

windows_name="CC-Switch-${tag}-Windows.msi"
macos_name="CC-Switch-${tag}-macOS.dmg"

select_asset() {
  local expected_name="$1"

  jq -ce --arg name "$expected_name" '
    [.assets[] | select(.name == $name and .state == "uploaded")]
    | if length == 1 then .[0] else error("asset missing or duplicated: " + $name) end
  ' <<<"$release_json"
}

windows_asset="$(select_asset "$windows_name")"
macos_asset="$(select_asset "$macos_name")"

read_asset_field() {
  local asset_json="$1"
  local filter="$2"

  jq -er "$filter" <<<"$asset_json"
}

validate_asset() {
  local asset_json="$1"
  local expected_name="$2"
  local expected_type="$3"
  local expected_prefix="https://github.com/${REPOSITORY}/releases/download/${tag}/"

  read_asset_field "$asset_json" '.id | select(type == "number" and . > 0)' >/dev/null
  read_asset_field "$asset_json" '.size | select(type == "number" and . > 0)' >/dev/null
  read_asset_field "$asset_json" '.updated_at | select(type == "string" and length > 0)' >/dev/null

  [[ "$(read_asset_field "$asset_json" '.name')" == "$expected_name" ]] || die "unexpected asset name for ${expected_name}"
  [[ "$(read_asset_field "$asset_json" '.content_type')" == "$expected_type" ]] || die "unexpected content type for ${expected_name}"

  local asset_url
  asset_url="$(read_asset_field "$asset_json" '.browser_download_url')"
  [[ "$asset_url" == "${expected_prefix}${expected_name}" ]] || die "unexpected download URL for ${expected_name}"

  local digest
  digest="$(read_asset_field "$asset_json" '.digest')"
  [[ "$digest" =~ ^sha256:[0-9a-fA-F]{64}$ ]] || die "missing SHA-256 digest for ${expected_name}"
}

validate_asset "$windows_asset" "$windows_name" 'application/x-msdownload'
validate_asset "$macos_asset" "$macos_name" 'application/x-apple-diskimage'

windows_id="$(read_asset_field "$windows_asset" '.id')"
windows_size="$(read_asset_field "$windows_asset" '.size')"
windows_updated_at="$(read_asset_field "$windows_asset" '.updated_at')"
windows_url="$(read_asset_field "$windows_asset" '.browser_download_url')"
windows_sha="$(read_asset_field "$windows_asset" '.digest' | sed 's/^sha256://')"

macos_id="$(read_asset_field "$macos_asset" '.id')"
macos_size="$(read_asset_field "$macos_asset" '.size')"
macos_updated_at="$(read_asset_field "$macos_asset" '.updated_at')"
macos_url="$(read_asset_field "$macos_asset" '.browser_download_url')"
macos_sha="$(read_asset_field "$macos_asset" '.digest' | sed 's/^sha256://')"

manifest_path="${DOWNLOAD_ROOT}/latest.json"
current_version=''

if [[ -f "$manifest_path" ]]; then
  jq -e '
    type == "object" and
    .schema_version == 1 and
    (.version | type == "string") and
    (.release_id | type == "number" and . > 0) and
    (.files["windows-x64"].sha256 | type == "string") and
    (.files["macos-universal"].sha256 | type == "string")
  ' "$manifest_path" >/dev/null || die 'existing latest.json is invalid; manual review required'

  current_version="$(jq -r '.version' "$manifest_path")"
  [[ "$current_version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || die 'existing latest.json has an invalid version'

  if [[ "$current_version" == "$tag" ]]; then
    current_release_id="$(jq -r '.release_id' "$manifest_path")"
    current_windows_sha="$(jq -r '.files["windows-x64"].sha256' "$manifest_path")"
    current_macos_sha="$(jq -r '.files["macos-universal"].sha256' "$manifest_path")"

    [[ "$current_windows_sha" =~ ^[0-9a-f]{64}$ ]] || die 'existing Windows SHA-256 is invalid'
    [[ "$current_macos_sha" =~ ^[0-9a-f]{64}$ ]] || die 'existing macOS SHA-256 is invalid'

    if [[ "$current_release_id" != "$release_id" ]] ||
       [[ "$current_windows_sha" != "$windows_sha" ]] ||
       [[ "$current_macos_sha" != "$macos_sha" ]]; then
      die "upstream assets changed without a tag change (${tag}); manual review required"
    fi
  else
    highest_version="$(printf '%s\n%s\n' "$current_version" "$tag" | sort -V | tail -n 1)"
    [[ "$highest_version" == "$tag" ]] || die "refusing release downgrade from ${current_version} to ${tag}"
  fi
fi

verify_file() {
  local file_path="$1"
  local expected_size="$2"
  local expected_sha="$3"

  [[ -f "$file_path" ]] || return 1
  [[ "$(stat -c '%s' "$file_path")" == "$expected_size" ]] || return 1
  [[ "$(sha256sum "$file_path" | awk '{print $1}')" == "$expected_sha" ]]
}

manifest_matches_release() {
  local source="${1:-$manifest_path}"

  jq -e \
    --arg version "$tag" \
    --argjson release_id "$release_id" \
    --arg published_at "$published_at" \
    --arg release_url "$release_url" \
    --arg windows_name "$windows_name" \
    --arg windows_url "/downloads/cc-switch/${tag}/${windows_name}" \
    --argjson windows_size "$windows_size" \
    --arg windows_sha "$windows_sha" \
    --argjson windows_asset_id "$windows_id" \
    --arg windows_updated_at "$windows_updated_at" \
    --arg macos_name "$macos_name" \
    --arg macos_url "/downloads/cc-switch/${tag}/${macos_name}" \
    --argjson macos_size "$macos_size" \
    --arg macos_sha "$macos_sha" \
    --argjson macos_asset_id "$macos_id" \
    --arg macos_updated_at "$macos_updated_at" '
      .schema_version == 1 and
      .version == $version and
      .release_id == $release_id and
      .published_at == $published_at and
      (.synced_at | type == "string" and test("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$")) and
      .release_url == $release_url and
      .files["windows-x64"].name == $windows_name and
      .files["windows-x64"].url == $windows_url and
      .files["windows-x64"].size == $windows_size and
      .files["windows-x64"].sha256 == $windows_sha and
      .files["windows-x64"].type == "application/x-msdownload" and
      .files["windows-x64"].asset_id == $windows_asset_id and
      .files["windows-x64"].updated_at == $windows_updated_at and
      .files["macos-universal"].name == $macos_name and
      .files["macos-universal"].url == $macos_url and
      .files["macos-universal"].size == $macos_size and
      .files["macos-universal"].sha256 == $macos_sha and
      .files["macos-universal"].type == "application/x-apple-diskimage" and
      .files["macos-universal"].asset_id == $macos_asset_id and
      .files["macos-universal"].updated_at == $macos_updated_at
    ' "$source" >/dev/null
}

final_version_dir="${DOWNLOAD_ROOT}/${tag}"
final_windows_path="${final_version_dir}/${windows_name}"
final_macos_path="${final_version_dir}/${macos_name}"

cleanup_old_versions() {
  local active_version="$1"
  local cutoff_seconds=$((RETENTION_HOURS * 3600))
  local now_seconds
  local directory
  local basename
  local age_seconds

  now_seconds="$(date +%s)"
  while IFS= read -r -d '' directory; do
    basename="${directory##*/}"
    [[ "$basename" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || continue
    [[ "$basename" != "$active_version" ]] || continue

    age_seconds=$((now_seconds - $(stat -c '%Y' "$directory")))
    if (( age_seconds >= cutoff_seconds )); then
      log "removing expired release directory ${basename}"
      rm -rf --one-file-system -- "$directory"
    fi
  done < <(find "$DOWNLOAD_ROOT" -mindepth 1 -maxdepth 1 -type d -name 'v*' -print0)
}

already_synchronized=false

if [[ "$current_version" == "$tag" ]] &&
   verify_file "$final_windows_path" "$windows_size" "$windows_sha" &&
   verify_file "$final_macos_path" "$macos_size" "$macos_sha"; then
  if manifest_matches_release; then
    already_synchronized=true
  else
    log "repairing metadata drift for ${tag}"
  fi
fi

stage_version_dir="${stage_dir}/${tag}"
mkdir -p -- "$stage_version_dir"

download_and_verify() {
  local asset_url="$1"
  local destination="$2"
  local expected_size="$3"
  local expected_sha="$4"
  local asset_name="${destination##*/}"
  local actual_size
  local actual_sha

  log "downloading ${asset_name}"
  curl "${curl_args[@]}" --output "$destination" "$asset_url"

  actual_size="$(stat -c '%s' "$destination")"
  [[ "$actual_size" == "$expected_size" ]] || die "size mismatch for ${asset_name}: expected ${expected_size}, got ${actual_size}"

  actual_sha="$(sha256sum "$destination" | awk '{print $1}')"
  [[ "$actual_sha" == "$expected_sha" ]] || die "SHA-256 mismatch for ${asset_name}"
}

if [[ -d "$final_version_dir" ]] &&
   verify_file "$final_windows_path" "$windows_size" "$windows_sha" &&
   verify_file "$final_macos_path" "$macos_size" "$macos_sha"; then
  log "reusing verified release directory ${tag}"
else
  if [[ -e "$final_version_dir" ]]; then
    die "release directory exists but failed verification: ${final_version_dir}"
  fi

  download_and_verify "$windows_url" "${stage_version_dir}/${windows_name}" "$windows_size" "$windows_sha"
  download_and_verify "$macos_url" "${stage_version_dir}/${macos_name}" "$macos_size" "$macos_sha"
  mv -- "$stage_version_dir" "$final_version_dir"
fi

healthcheck_asset() {
  local public_url="$1"
  local expected_size="$2"
  local expected_sha="$3"
  local mode="$4"
  local headers
  local reported_size
  local public_copy

  [[ "$HEALTHCHECK_ENABLED" == true ]] || return 0

  if [[ "$mode" == full ]]; then
    public_copy="$(mktemp "${stage_dir}/.public.XXXXXX")"
    curl --fail --silent --show-error --location --retry 1 --retry-all-errors --retry-max-time 600 --max-time 600 \
      --header "Cache-Control: no-cache" --header "User-Agent: ${USER_AGENT}" \
      --output "$public_copy" "$public_url"
    verify_file "$public_copy" "$expected_size" "$expected_sha" || die "public content verification failed for ${public_url}"
    rm -f -- "$public_copy"
    return 0
  fi

  [[ "$mode" == head ]] || die "invalid public health check mode: ${mode}"
  headers="$(curl --fail --silent --show-error --location --head --retry 2 --retry-all-errors --retry-max-time 120 --max-time 60 \
    --header "Cache-Control: no-cache" --header "User-Agent: ${USER_AGENT}" "$public_url")"
  reported_size="$(awk 'tolower($1) == "content-length:" { gsub("\\r", "", $2); value=$2 } END { print value }' <<<"$headers")"
  [[ "$reported_size" == "$expected_size" ]] || die "public health check size mismatch for ${public_url}"
}

windows_public_url="${PUBLIC_BASE_URL}/${tag}/${windows_name}"
macos_public_url="${PUBLIC_BASE_URL}/${tag}/${macos_name}"
asset_healthcheck_mode='head'
if [[ "$already_synchronized" == false ]]; then
  asset_healthcheck_mode='full'
fi

healthcheck_asset "$windows_public_url" "$windows_size" "$windows_sha" "$asset_healthcheck_mode"
healthcheck_asset "$macos_public_url" "$macos_size" "$macos_sha" "$asset_healthcheck_mode"

release_snapshot_is_still_latest() {
  local latest_json

  if ! latest_json="$(curl "${curl_args[@]}" "$RELEASE_API")"; then
    return 1
  fi

  jq -e \
    --arg tag "$tag" \
    --argjson release_id "$release_id" \
    --arg published_at "$published_at" \
    --arg release_url "$release_url" \
    --arg windows_name "$windows_name" \
    --arg windows_url "$windows_url" \
    --arg windows_sha "sha256:${windows_sha}" \
    --argjson windows_size "$windows_size" \
    --argjson windows_id "$windows_id" \
    --arg windows_updated_at "$windows_updated_at" \
    --arg macos_name "$macos_name" \
    --arg macos_url "$macos_url" \
    --arg macos_sha "sha256:${macos_sha}" \
    --argjson macos_size "$macos_size" \
    --argjson macos_id "$macos_id" \
    --arg macos_updated_at "$macos_updated_at" '
      [.assets[] | select(.name == $windows_name and .state == "uploaded")] as $windows |
      [.assets[] | select(.name == $macos_name and .state == "uploaded")] as $macos |
      .draft == false and
      .prerelease == false and
      .tag_name == $tag and
      .id == $release_id and
      .published_at == $published_at and
      .html_url == $release_url and
      ($windows | length) == 1 and
      $windows[0].id == $windows_id and
      $windows[0].size == $windows_size and
      $windows[0].digest == $windows_sha and
      $windows[0].content_type == "application/x-msdownload" and
      $windows[0].browser_download_url == $windows_url and
      $windows[0].updated_at == $windows_updated_at and
      ($macos | length) == 1 and
      $macos[0].id == $macos_id and
      $macos[0].size == $macos_size and
      $macos[0].digest == $macos_sha and
      $macos[0].content_type == "application/x-apple-diskimage" and
      $macos[0].browser_download_url == $macos_url and
      $macos[0].updated_at == $macos_updated_at
    ' <<<"$latest_json" >/dev/null
}

release_snapshot_is_still_latest || die 'latest release changed during synchronization; retry on the next timer run'

public_manifest_matches_release() {
  local manifest_check_url
  local public_manifest

  manifest_check_url="${PUBLIC_BASE_URL}/latest.json?sync=$(date +%s)"
  if ! public_manifest="$(curl --fail --silent --show-error --location --retry 2 --retry-all-errors --retry-max-time 120 --max-time 60 \
      --header 'Cache-Control: no-cache' --header "User-Agent: ${USER_AGENT}" "$manifest_check_url")"; then
    return 1
  fi

  manifest_matches_release - <<<"$public_manifest"
}

if [[ "$already_synchronized" == true ]]; then
  if [[ "$HEALTHCHECK_ENABLED" == true ]]; then
    public_manifest_matches_release || die 'public manifest health check failed'
  fi

  log "${tag} is already synchronized and healthy"
  cleanup_old_versions "$tag"
  exit 0
fi

synced_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
new_manifest="${stage_dir}/latest.json"

jq -n \
  --arg version "$tag" \
  --argjson release_id "$release_id" \
  --arg published_at "$published_at" \
  --arg synced_at "$synced_at" \
  --arg release_url "$release_url" \
  --arg windows_name "$windows_name" \
  --arg windows_url "/downloads/cc-switch/${tag}/${windows_name}" \
  --argjson windows_size "$windows_size" \
  --arg windows_sha "$windows_sha" \
  --argjson windows_asset_id "$windows_id" \
  --arg windows_updated_at "$windows_updated_at" \
  --arg macos_name "$macos_name" \
  --arg macos_url "/downloads/cc-switch/${tag}/${macos_name}" \
  --argjson macos_size "$macos_size" \
  --arg macos_sha "$macos_sha" \
  --argjson macos_asset_id "$macos_id" \
  --arg macos_updated_at "$macos_updated_at" \
  '{
    schema_version: 1,
    version: $version,
    release_id: $release_id,
    published_at: $published_at,
    synced_at: $synced_at,
    release_url: $release_url,
    files: {
      "windows-x64": {
        name: $windows_name,
        url: $windows_url,
        size: $windows_size,
        sha256: $windows_sha,
        type: "application/x-msdownload",
        asset_id: $windows_asset_id,
        updated_at: $windows_updated_at
      },
      "macos-universal": {
        name: $macos_name,
        url: $macos_url,
        size: $macos_size,
        sha256: $macos_sha,
        type: "application/x-apple-diskimage",
        asset_id: $macos_asset_id,
        updated_at: $macos_updated_at
      }
    }
  }' >"$new_manifest"

previous_manifest="${stage_dir}/previous-latest.json"
if [[ -f "$manifest_path" ]]; then
  cp -- "$manifest_path" "$previous_manifest"
fi

if [[ -n "$current_version" && "$current_version" != "$tag" && -d "${DOWNLOAD_ROOT}/${current_version}" ]]; then
  touch -- "${DOWNLOAD_ROOT}/${current_version}"
fi

mv -- "$new_manifest" "$manifest_path"

if [[ "$HEALTHCHECK_ENABLED" == true ]]; then
  if ! public_manifest_matches_release; then
    if [[ -f "$previous_manifest" ]]; then
      mv -- "$previous_manifest" "$manifest_path"
    else
      rm -f -- "$manifest_path"
    fi
    die 'public manifest health check failed; previous manifest restored'
  fi
fi

cleanup_old_versions "$tag"
log "successfully synchronized CC Switch ${tag}"
