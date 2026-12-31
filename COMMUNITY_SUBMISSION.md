# ArtCraft Community Catalog Submission Metadata

## Catalog Entry (`launcher-catalog.toml`)

```toml
[[apps]]
id = "lenscraft"
name = "LensCraft"
kind = "community"
publisher = "mofinnear"
tagline = "Lightweight native macOS image, RAW & PDF viewer"
repo = "mofinnear/lenscraft"
mac_bundle_id = "io.github.mofinnear.lenscraft"
mac_bundle_name = "LensCraft"
```

## Compliance Checklist

- [x] Open-source under MIT License (`LICENSE`)
- [x] Own reverse-DNS Bundle ID (`io.github.mofinnear.lenscraft`)
- [x] Universal macOS binary (`arm64` + `x86_64`), `LSMinimumSystemVersion = 13.0`
- [x] Automated GitHub Actions release producing `lenscraft-<version>-macos-universal.dmg` + `SHA256SUMS.txt`
- [x] 512×512 PNG catalog icon (`assets/lenscraft-512.png`, < 256 KiB)
- [x] Community ad-hoc signed (`mac_team` omitted; open-only mode)
