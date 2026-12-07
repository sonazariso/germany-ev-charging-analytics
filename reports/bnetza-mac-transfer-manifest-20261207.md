# BNetzA typed-separation transfer manifest — 2026-12-07

This is a non-self-referential SHA-256 inventory of the BNetzA lossless
RAW-to-typed separation package prepared in this workspace. The files below
are the scoped new or modified implementation, evidence, and documentation
artifacts. The manifest itself is excluded from its own hash list.

## Status boundary

The package is `BNETZA_TECHNICAL_SEPARATION_COMPLETE`. The approved-user
migration committed, and the separate final independent validator passed with
exit code zero. The earlier failed validator report and stdout/stderr evidence
remain preserved. The final RAW/CTL fingerprints match the pre-migration
baseline; the migration must not be rerun.
The supplied ZIP and extracted `_codex_tmp` directory are inputs/temporary
workspace material, not transfer artifacts. Historical BBSR/KBA source,
migration, and evidence artifacts are not included except for the two roadmap
and RAW-ingestion documentation files explicitly updated with this handoff.

## v2 reference correction

The original Windows-to-Mac ZIP omitted two authoritative runner-repair
reports that existed in the project at the time of packaging. The corrected v2
package restores the original filenames and contents below; no similar report
was renamed or substituted. The original ZIP remains unchanged. Historical
links in the preserved roadmap and RAW-ingestion documents continue to point to
external BBSR, KBA, and broader RAW-ingestion artifacts outside this scoped
BNetzA package.

## SHA-256 inventory

| Path | SHA-256 |
|---|---|
| `docs/bnetza-typed-model-separation.md` | `c078e2656e31a35739846e95f4e3eee2b4270e38e7bd69a416a6703a3eb10d1f` |
| `docs/project-roadmap.md` | `35efe9cccff9a258a520d99acc3a7f1e4ef2de66b178b73e4561233f7b7d9a39` |
| `docs/sqlserver-raw-ingestion.md` | `b6d4eba867eb7e27abf18a106284570fccb9c636b4c3850660bb56ccebf8d327` |
| `sql/migrations/20261207_01_create_bnetza_typed_model.sql` | `204272a6eaaf36af40f164a8e25189f84006133ccc27a924c46478540d0d2455` |
| `sql/bnetza_validation/00_bnetza_source_readiness.sql` | `89af05260b316a3082aeb5906d3e37eea3ebf9496b5c00c31a302bfea445afaa` |
| `sql/bnetza_validation/01_validate_bnetza_typed_model.sql` | `8602713dd54ab7cdd44c1115a85b9fe9d89a802fe21e41a24ee399fd39f35fc8` |
| `sql/bnetza_validation/02_diagnose_bnetza_position_slot.sql` | `c1a22c4fd398081a1a220ee8159415e059eb48027470bde4cb4db8f3221f12a3` |
| `sql/bnetza_validation/03_bnetza_raw_baseline.sql` | `648107a438d80c933c4be7507171f68fa918d9ae664ba08db56ceb7558daa4d8` |
| `sql/bnetza_validation/04_verify_bnetza_rollback_state.sql` | `4c1cd6d6f1e824200b2fa768e2cf09ebd9a480f01fb69a560d46c2a1e80cf16e` |
| `tools/audit_bnetza_source_separation.py` | `e94a983ebb3a6d84258bd32514d1330cb994a5e3bc0ed320b7969e399f60513d` |
| `tools/deploy_bnetza_typed_model.ps1` | `7304dd2461fcd9bdb510d49f44cecbd1e1f9b89f72624db5155bceb2cf35d15c` |
| `tools/run_bnetza_negative_tests.py` | `ffd130e0430c88a52f7cf69ea87bdf9aed3f2685db77bc5b0b0022a05f7816ee` |
| `tests/test_bnetza_typed_separation_static.py` | `bf62dddfdce74788c2693fc02609c34aaf574b4522b2f02e32720b8981151b98` |
| `reports/bnetza-source-reader-20261207.json` | `490078b3735bc8621b895048ff1138440425580fe82f6d68453bfe738f41eae5` |
| `reports/bnetza-source-audit-20261207.json` | `72cf2e79429eb4ca34529e4dd5de9dd1d0789f1d91bf41457d8615cc415e0132` |
| `reports/bnetza-source-audit-20261207.md` | `86d059ff78c1b148e14f1c3d6c6ba169645d0669386a5433eec19be51f2d4a5a` |
| `reports/bnetza-negative-tests-20261207.json` | `a13871ff6bb55c3158b0d2f60db23cc37880da9ee93e8d768cb6f720218aceef` |
| `reports/bnetza-negative-tests-runner-repair-20261207.json` | `20f922f8314fbe41683631365f274c7f5855d6590135832d6d0002e5b082cc38` |
| `reports/bnetza-negative-tests-static-recheck.json` | `cc0bd8446042d4f159e42bddfcbc335f59f987d5188f1c622c81436ed16f3099` |
| `reports/bnetza-sql-parser-20261207.json` | `e6cc2e7e697aad3a5c14ab30dab79fd317d36efd31d5edbbe92af5d641329e5b` |
| `reports/bnetza-deployment-readiness-20261207.json` | `ff9069f07dcf6e83be0a89d0522a5875ba5104b605efd6637cdb91e29867f26d` |
| `reports/bnetza-deployment-readiness-runner-repair-20261207.json` | `c3679668af3d6205b7f0aed163c2e66d9092e206f452b7e9852314d62a53d05e` |
| `reports/bnetza-raw-baseline-20261207.json` | `552fae169bd87e23c85850af2a654ba726b14d084c3d8ad53969353964596d20` |
| `reports/bnetza-full-test-run-20261207.json` | `43e6738d3b9b898e826f84e301d73c3c35bb53123715b3c789d163904b2821da` |
| `reports/bnetza-typed-deployment-20261207T105354Z.json` | `55f00a482f4c6d88391c2ac417ef780d345da93397978a95841a390f6d6db8a8` |
| `reports/bnetza-collation-repair-20261207T154313Z.json` | `49bcf0818e3a1d29f5b69c8c1a95cbafd1d5a4903a549b91268404438d4c6e7d` |
| `reports/bnetza-negative-tests-collation-repair-20261207.json` | `ad4b101fd525260936c19dcb69f16f8638f39bd482bb78b579587dd12f9c50a3` |
| `reports/bnetza-typed-deployment-20261207T155053Z.json` | `ddce5b2b3f198b49abbd51d1f1ff9a69d34bf48c3fb06f4f4661cf35307eec09` |
| `reports/bnetza-validator-20261207T155053Z.stdout.txt` | `dc22a15981b09d271c5363c447b8a7ac6dc42ca8eb794d1eb27e700a54166e4d` |
| `reports/bnetza-validator-20261207T155053Z.stderr.txt` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `reports/bnetza-migration-20261207T155053Z.stdout.txt` | `36b9cb16e7ead0895527f1829a92a1fb74952721a6f068f826f5c9b00dbcf5a7` |
| `reports/bnetza-migration-20261207T155053Z.stderr.txt` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `reports/bnetza-baseline-before-20261207T155053Z.stdout.txt` | `729cd18067e0ed573d5ffd3c1156287c323075c28f2b295c4177018dd000f7a0` |
| `reports/bnetza-baseline-before-20261207T155053Z.stderr.txt` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `reports/bnetza-validator-repair-20261207T161730Z.json` | `7e05f35578fda708acaf92fe9dfd761ea4ef5568a417aef41c13e86418816e55` |
| `reports/bnetza-negative-tests-validator-repair-20261207T161642Z.json` | `57b29708ed440992b67b81c369ed20bae3911d32a9d02d9acd283f496919134a` |
| `reports/bnetza-postcommit-validation-20261207-163132.stdout.txt` | `39a718ff38e6e9ac9369acac1d8f40fcdb3da1f0f033a8d7aa948cd3f86ac98f` |
| `reports/bnetza-postcommit-validation-20261207-163132.stderr.txt` | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `reports/bnetza-negative-tests-final-20261207.json` | `d13eff8da5738b3f2ea6a885ba1f76bf0fe5c7a53e59e94a1d063ffc73349fda` |
| `reports/bnetza-final-technical-separation-20261207T163132Z.md` | `03f8efeff431c9a306f533b879de2f5b7213aaf795fa8dc02c4953b88fd73bfa` |
| `reports/bnetza-deployment-readiness-final-20261207T163132Z.json` | `89c6e65051a5b840e936013af9666cc5e3c2cd4d8227e2ec8330bb4d1f62c28c` |

After transfer, recompute these hashes on the destination before any live
execution. The source workbook hash must independently remain
`1e82c1734b17e17e51092a0f9460a5e204888569fb12aa5940b30e9cdb726342`.
