# Amazon Appstore build

This repo is the Amazon variant of github.com/zdmgold/Ruach. It differs from main in a few files only, all listed in `tools/amazon/`:

| Change | How it is kept |
| --- | --- |
| No `in_app_purchase` and no `in_app_review` | `sync.py` removes them from `app/pubspec.yaml`; `billing_service.dart` and `review_service.dart` come from `tools/amazon/overlay/` |
| Remove Ads shows "not yet available" | the Amazon `BillingService` returns `PurchaseResult.unavailable` (message in 11 languages, from main) |
| Rating link opens the Amazon listing | Amazon `ReviewService` opens `amzn://apps/android?p=com.zdmgold.ruach`, web fallback |
| Amazon Appstore queries | added to the manifest by `sync.py` |
| Separate AdMob ids | `tools/amazon/overlay/app/lib/core/config/ad_units.dart` and `tools/amazon/admob_app_id.txt` (Google sample ids until production ids exist) |
| Amazon build | `.github/workflows/amazon_build.yml` (manual; `test` or `release`) |
| Listing, icons 114 and 512 | `store_submission/amazon/` |

## Updating from main

```
git clone https://github.com/zdmgold/Ruach /tmp/ruach-main     # a clean checkout of main
python3 tools/amazon/sync.py /tmp/ruach-main
git diff --stat && git add -A && git commit
```
CI (`check.yml`) judges the result. Upstream changes to a file listed in `overlay/` need the overlay copy updated by hand.

## Before submitting

- Add the four `ANDROID_*` secrets to this repo too (same values as main) if the release APK should use the Ruach key.
- Create the Amazon AdMob app and ad units, then put the ids in the overlay and `admob_app_id.txt`.
- Test on a real Fire tablet or an Amazon virtual device: 3D rendering and frame rate on Fire hardware are unproven.
