# BBSR field mapping and coverage matrix

## Strict numeric preservation policy

Original BBSR source text remains authoritative. The mapping does not round,
truncate, approximate, or silently replace numeric values. Municipality and
district `fl25` occurrences remain independent RAW facts, and typed promotion
requires proof of exact decimal preservation. The prior four-decimal comparison
is historical evidence only, not an accepted final-model reconciliation rule.
Exact source differences remain visible, and typed conversion requires proof of
no loss.

Stage 01 strict numeric preservation is `PASS`: 400 district rows were checked,
with 131 `EXACT_MATCH` rows, 269 `SOURCE_VALUES_DIFFER` rows, 0
`INVALID_OR_MISSING` rows, and maximum absolute difference
`0.00000000000020600`. This is not a claim of exact equality for all district
aggregates. Lossless source numeric validation is `PASS`; future typed promotion
is `NOT APPROVED`.

Status: `VERIFIED — IMPLEMENTED AND RUNTIME-VALIDATED` (2026-11-27 UTC)

This matrix reviews every tabular source field in the approved BBSR workbook.
It is a candidate mapping, not an implementation instruction. The source
workbook and `raw.BbsrRows` remain authoritative. No field is silently dropped.
The typed model is implemented for the approved source snapshot. Stage 02
field coverage and type safety are `PASS`; source-domain interpretation remains
`PENDING_REVIEW` only where it does not affect preservation or the deployed
typed contract.

## Scope and counting

| Scope | Source fields/rows | Treatment |
|---|---:|---|
| `Administrativ` | 16 fields | Municipality source; all 16 have exact duplicate evidence in `Gemeindereferenz` |
| `Gemeindereferenz (inkl. Kreise)` | 150 fields | 75 municipality-side fields plus district relationship/reference fields |
| `Kreisreferenz` | 76 fields | District source; 400 `Data` rows |
| `Metropolregionen` | 4 fields | District-to-metropolitan-region relationship; 448 source rows (296 genuine memberships, 152 `NO_REGION`) |
| `Grenzregionen` | 4 fields | District-to-border-region relationship; 408 source rows (95 genuine memberships, 313 `NO_REGION`) |
| `Nutzungshinweise` | 1 positional column, 14 retained rows (10 `Metadata`, 4 `Blank`) | Metadata/provenance, not a tabular field header; retained in RAW and control metadata |
| **Total tabular fields reviewed** | **250** | **250 mapped to a candidate disposition; 0 unmapped** |

The matrix uses the exact workbook field spelling and exact row-2 German
description. `RAW` is the current positional column in `raw.BbsrRows`; its
position is worksheet-local and is not a semantic rename. The candidate target
names below are logical names only.

## Rule and status legend

The `Rule` code in each row expands all required design attributes: proposed
type, source grain, nullability, target table, transformation, duplicate/shared
source relationship, and validation status. The `Version` column is `V25-ND`
for all tabular fields: source territorial version/year 2025, with no row-level
date inferred. `Nutzungshinweise!A1` is the only explicit `2025-12-31` source
date.

| Rule | Candidate mapping |
|---|---|
| `M-ID` | Municipality-grain textual identifier disposition; the entity identity key is `GEM2025 NVARCHAR(8) NOT NULL`; preserve exact Unicode text/leading zeros; `GEM2025_RS` is `NVARCHAR(12) NOT NULL` with a source-version unique constraint; other code fields are not automatically keys |
| `M-TEXT` | `BbsrMunicipality`; explicit per-field `NVARCHAR(n)` widths from the exact profile; nullable unless a key; preserve Unicode/name/classification text without trimming |
| `M-CAT` | `BbsrMunicipality`; explicit per-field `NVARCHAR(n)` widths from the exact profile; nullable; preserve categorical code/label text; no lookup-table normalization |
| `M-NUM` | `BbsrMunicipality`; source `bev25` remains `NVARCHAR(7)` and the deployed sidecar is nullable `BIGINT`; parse exact integer only and never default blank/invalid text to zero |
| `M-AREA` | `BbsrMunicipality`; municipality grain; deployed `decimal(21,17)` sidecar beside exact source text; nullable; exact conversion proved without rounding or tolerance |
| `M-FLAG` | Reserved municipality flag disposition; no current mapping row is assigned to this rule. Do not infer a Boolean field or force a source field into this rule; any future use requires field-specific semantic evidence. |
| `M-DIST` | `BbsrMunicipality.KRS2025 NVARCHAR(8) NOT NULL` foreign key to same-version `BbsrDistrict`; exact text preserved; municipality-to-district matching and composite FK pass |
| `D-ID` | District-grain textual identifier disposition; the entity identity key is `KRS2025 NVARCHAR(8) NOT NULL`; preserve exact Unicode text/leading zeros; district classification codes are not automatically primary or unique keys |
| `D-TEXT` | `BbsrDistrict`; explicit per-field `NVARCHAR(n)` widths from the exact profile; nullable unless a key; preserve Unicode text and source values exactly |
| `D-CAT` | Reserved district classification disposition; no current mapping row is assigned to this rule. Classification codes remain source text and are not automatically unique identifiers or primary keys; any future assignment requires field-specific review. |
| `D-NUM` | `BbsrDistrict`; district grain; deployed `bigint` sidecar beside exact source text; nullable; exact integer parse only; `bev25` reconciliation verified for all 400 districts |
| `D-AREA` | `BbsrDistrict`; district grain; source `fl25 NVARCHAR(18)` remains authoritative beside deployed nullable `DECIMAL(21,17)`; exact arithmetic sidecar and 131 exact/269 genuine source differences are runtime-validated |
| `D-CLASS` | `BbsrDistrict`; district grain; `Bez_KRS NVARCHAR(16)` nullable; canonical source selected only after the source-wide binary consistency gate; `Bez_KRS` inconsistency evidence is 0 and provenance is retained |
| `DUP-ADM` | Shared source field: `Administrativ` occurrence maps to the canonical municipality/district target also populated from `Gemeindereferenz`; no second typed column; all 16 corresponding fields match exactly for 10,949 municipalities; RAW occurrence retained |
| `DUP-GREF-D` | Shared district source field: `Gemeindereferenz` district occurrence maps to `BbsrDistrict`; 71 fields are exact and `AAB_NAME`, `N2D_NAME`, and `AAV_NAME` are comparison-only normalized with verified counts; source values remain unchanged |
| `REL-KRS` | Relationship worksheet; `BbsrDistrictRegionMembership.KRS2025 NVARCHAR(8) NOT NULL` foreign key; `KRS_NAME NVARCHAR(44) NOT NULL` is validation/lineage text, not a second canonical district name; cross-sheet coverage and Stage 05 FK validation pass |
| `REL-METRO` | `BbsrDistrictRegionMembership`; `RegionType='Metropolregion'`, `RegionCode NVARCHAR(3)`, `RegionName NVARCHAR(56)`; exact source text preserved; 448 rows/400 districts verified, including 152 explicit `999`/`keine Metropolregion` rows; `MembershipStatus` runtime-validated |
| `REL-BORDER` | `BbsrDistrictRegionMembership`; `RegionType='Grenzregion'`, `RegionCode NVARCHAR(3)`, `RegionName NVARCHAR(56)`; exact source text and `KGN2024` source name preserved; 408 rows/400 districts verified, including 313 explicit `99`/`keine Grenzregion` rows; `MembershipStatus` runtime-validated |
| `CMP-AAB` | Comparison-only rule for `AAB_NAME`: NFC, replace `U+0096` with `U+2013`, normalize whitespace for equality; 8,854 exact and 2,095 dash-only differences; source text is not changed |
| `CMP-N2D` | Comparison-only rule for `N2D_NAME`: NFC, normalize whitespace for equality; 10,694 exact and 255 whitespace-only differences; source text is not changed |
| `CMP-AAV` | Comparison-only rule for `AAV_NAME`: NFC, normalize whitespace for equality; 10,949 whitespace-only differences; source text is not changed |

`Proposed clearer name` is represented by the candidate target column in each
row. Original field names are retained when they are clear. `bev25` and `fl25`
receive grain-qualified analytical names (`Population2025` and
`AreaKm2_2025`) because the same source names occur at municipality and district
grain. The original names remain in RAW and in this matrix.

Only `GEM2025` and `KRS2025` are entity identity keys in this mapping. `BLD2025`,
`DUG2025`, `GR22025`, `GZ22025`, and all other BBSR geographic/classification
codes are preserved as source text, including leading zeros, but have no implied
primary-key or uniqueness constraint. The `M-ID` and `D-ID` row dispositions do
not override this rule. Candidate widths such as `nvarchar(50)`,
`nvarchar(512)`, and `nvarchar(2000)` are storage proposals only: Stage 02
technical safety does not prove a final field-specific width. Exact MaxLength
evidence and explicit user approval remain required, and fields are not
automatically promoted to `nvarchar(2000)`.

## `Administrativ` — 16 fields

| Pos | RAW | Original source field | Original German description | English meaning | Proposed clearer name / target | Rule | Version |
|---:|---|---|---|---|---|---|---|
| 1 | `col_a` | `GEM2025` | Gemeinden (2025) Kennziffer | Municipality identifier | `GEM2025` → `BbsrMunicipality.GEM2025` | `DUP-ADM` / `M-ID` | V25-ND |
| 2 | `col_b` | `GEM2025_RS` | Gemeinden (2025) Regionalschlüssel | Municipality regional key | `GEM2025_RS` → `BbsrMunicipality.GEM2025_RS` | `DUP-ADM` / `M-ID` | V25-ND |
| 3 | `col_c` | `GEM_NAME` | Gemeinden (2025) Name | Municipality name | `GEM_NAME` → `BbsrMunicipality.GEM_NAME` | `DUP-ADM` / `M-TEXT` | V25-ND |
| 4 | `col_d` | `Bez_GEM` | Gemeinden (2025) Bezeichnung | Municipality classification/description | `Bez_GEM` → `BbsrMunicipality.Bez_GEM` | `DUP-ADM` / `M-CAT` | V25-ND |
| 5 | `col_e` | `bev25` | Einwohner 2025 | Municipality population, 2025 | `Population2025` | `DUP-ADM` / `M-NUM` | V25-ND |
| 6 | `col_f` | `fl25` | Fläche 2025 in km² | Municipality area, 2025, km² | `fl25` (optional alias `AreaKm2_2025`) | `DUP-ADM` / `M-AREA` | V25-ND |
| 7 | `col_g` | `PLZ_Verwaltungssitz` | PLZ Verwaltungssitz | Postal code of administrative seat | `PLZ_Verwaltungssitz` | `DUP-ADM` / `M-ID` | V25-ND |
| 8 | `col_h` | `PLZ_multi` | PLZ mehrere (ja/nein) | Multiple postal codes code | `PLZ_multi` | `DUP-ADM` / `M-CAT` | V25-ND |
| 9 | `col_i` | `BWK` | Bundeswahlkreis | Federal electoral district | `BWK` | `DUP-ADM` / `M-ID` | V25-ND |
| 10 | `col_j` | `BWK_multi` | Bundeswahlkreis mehrere | Multiple electoral districts code | `BWK_multi` | `DUP-ADM` / `M-CAT` | V25-ND |
| 11 | `col_k` | `VWG2025` | Gemeindeverbände (2025) Kennziffer | Municipal association identifier | `VWG2025` | `DUP-ADM` / `M-ID` | V25-ND |
| 12 | `col_l` | `VWG_NAME` | Gemeindeverbände (2025) Name | Municipal association name | `VWG_NAME` | `DUP-ADM` / `M-TEXT` | V25-ND |
| 13 | `col_m` | `Bez_VWG` | Gemeindeverbände (2025) Bezeichnung | Municipal association classification | `Bez_VWG` | `DUP-ADM` / `M-CAT` | V25-ND |
| 14 | `col_n` | `KRS2025` | Kreise (2025) Kennziffer | District identifier | `KRS2025` → district FK | `DUP-ADM` / `M-DIST` | V25-ND |
| 15 | `col_o` | `KRS_NAME` | Kreise (2025) Name | District name | `KRS_NAME` via `BbsrDistrict` | `DUP-ADM` / `D-TEXT` | V25-ND |
| 16 | `col_p` | `Bez_KRS` | Kreise (2025) Bezeichnung | District classification/description | `Bez_KRS` → `BbsrDistrict` | `DUP-ADM` / `D-CLASS` | V25-ND |

## `Gemeindereferenz (inkl. Kreise)` — 150 fields

Positions 1–13 and 76–78 are shared with `Administrativ`; positions 79–150
are shared district reference attributes with `Kreisreferenz` positions 5–76.
The source occurrence remains in RAW even when the candidate typed model stores
the value once at its canonical grain.

| Pos | RAW | Original source field | Original German description | English meaning | Proposed clearer name / target | Rule | Version |
|---:|---|---|---|---|---|---|---|
| 1 | `col_a` | `GEM2025` | Gemeinden (2025) Kennziffer | Municipality identifier | `GEM2025` | `DUP-ADM` / `M-ID` | V25-ND |
| 2 | `col_b` | `GEM2025_RS` | Gemeinden (2025) Regionalschlüssel | Municipality regional key | `GEM2025_RS` | `DUP-ADM` / `M-ID` | V25-ND |
| 3 | `col_c` | `GEM_NAME` | Gemeinden (2025) Name | Municipality name | `GEM_NAME` | `DUP-ADM` / `M-TEXT` | V25-ND |
| 4 | `col_d` | `Bez_GEM` | Gemeinden (2025) Bezeichnung | Municipality classification | `Bez_GEM` | `DUP-ADM` / `M-CAT` | V25-ND |
| 5 | `col_e` | `bev25` | Einwohner 2025 | Municipality population, 2025 | `Population2025` | `DUP-ADM` / `M-NUM` | V25-ND |
| 6 | `col_f` | `fl25` | Fläche 2025 in km² | Municipality area, 2025, km² | `fl25` (optional alias `AreaKm2_2025`) | `DUP-ADM` / `M-AREA` | V25-ND |
| 7 | `col_g` | `PLZ_Verwaltungssitz` | PLZ Verwaltungssitz | Administrative-seat postal code | `PLZ_Verwaltungssitz` | `DUP-ADM` / `M-ID` | V25-ND |
| 8 | `col_h` | `PLZ_multi` | PLZ mehrere (ja/nein) | Multiple postal codes code | `PLZ_multi` | `DUP-ADM` / `M-CAT` | V25-ND |
| 9 | `col_i` | `BWK` | Bundeswahlkreis | Federal electoral district | `BWK` | `DUP-ADM` / `M-ID` | V25-ND |
| 10 | `col_j` | `BWK_multi` | Bundeswahlkreis mehrere | Multiple electoral districts code | `BWK_multi` | `DUP-ADM` / `M-CAT` | V25-ND |
| 11 | `col_k` | `VWG2025` | Gemeindeverbände (2025) Kennziffer | Municipal association identifier | `VWG2025` | `DUP-ADM` / `M-ID` | V25-ND |
| 12 | `col_l` | `VWG_NAME` | Gemeindeverbände (2025) Name | Municipal association name | `VWG_NAME` | `DUP-ADM` / `M-TEXT` | V25-ND |
| 13 | `col_m` | `Bez_VWG` | Gemeindeverbände (2025) Bezeichnung | Municipal association classification | `Bez_VWG` | `DUP-ADM` / `M-CAT` | V25-ND |
| 14 | `col_n` | `AAG2025` | Arbeitsagenturbezirke - Geschäftsstellen (2025) Kennziffer | Employment-agency branch identifier | `AAG2025` | `M-ID` | V25-ND |
| 15 | `col_o` | `AAG_NAME` | Arbeitsagenturbezirke - Geschäftsstellen (2025) Name | Employment-agency branch name | `AAG_NAME` | `M-TEXT` | V25-ND |
| 16 | `col_p` | `GMB2025` | BBSR-Mittelbereiche (2025) Kennziffer | BBSR middle-area identifier | `GMB2025` | `M-ID` | V25-ND |
| 17 | `col_q` | `GMB_NAME` | BBSR-Mittelbereiche (2025) Name | BBSR middle-area name | `GMB_NAME` | `M-TEXT` | V25-ND |
| 18 | `col_r` | `DUG2025` | Degree of Urbanisation (Gemeinden) (2025) Kennziffer | Degree of urbanisation, municipalities, code | `DUG2025` | `M-ID` | V25-ND |
| 19 | `col_s` | `DUG_NAME` | Degree of Urbanisation (Gemeinden) (2025) Name | Degree of urbanisation, municipalities, name | `DUG_NAME` | `M-TEXT` | V25-ND |
| 20 | `col_t` | `DUV2025` | Degree of Urbanisation (Gemeindeverbände) (2025) Kennziffer | Degree of urbanisation, municipal associations, code | `DUV2025` | `M-ID` | V25-ND |
| 21 | `col_u` | `DUV_NAME` | Degree of Urbanisation (Gemeindeverbände) (2025) Name | Degree of urbanisation, municipal associations, name | `DUV_NAME` | `M-TEXT` | V25-ND |
| 22 | `col_v` | `FUC2025` | Functional Urban Area (City/Pendlerzone) (2025) Kennziffer | Functional urban area city/commuter zone code | `FUC2025` | `M-ID` | V25-ND |
| 23 | `col_w` | `FUC_NAME` | Functional Urban Area (City/Pendlerzone) (2025) Name | Functional urban area city/commuter zone name | `FUC_NAME` | `M-TEXT` | V25-ND |
| 24 | `col_x` | `FUA2025` | Functional Urban Area (2025) Kennziffer | Functional urban area code | `FUA2025` | `M-ID` | V25-ND |
| 25 | `col_y` | `FUA_NAME` | Functional Urban Area (2025) Name | Functional urban area name | `FUA_NAME` | `M-TEXT` | V25-ND |
| 26 | `col_z` | `GEB2025` | Großstadtregionen (2025) Kennziffer | Metropolitan city-region code | `GEB2025` | `M-ID` | V25-ND |
| 27 | `col_aa` | `GEB_NAME` | Großstadtregionen (2025)Name | Metropolitan city-region name | `GEB_NAME` | `M-TEXT` | V25-ND |
| 28 | `col_ab` | `GGR2025` | Großstadtregionaler Einzugsbereich (2025) Kennziffer | Metropolitan regional catchment code | `GGR2025` | `M-ID` | V25-ND |
| 29 | `col_ac` | `GGR_NAME` | Großstadtregionaler Einzugsbereich (2025) Name | Metropolitan regional catchment name | `GGR_NAME` | `M-TEXT` | V25-ND |
| 30 | `col_ad` | `GIB2025` | IHK-Bezirke (2025) Kennziffer | Chamber of industry and commerce district code | `GIB2025` | `M-ID` | V25-ND |
| 31 | `col_ae` | `GIB_NAME` | IHK-Bezirke (2025) Name | Chamber of industry and commerce district name | `GIB_NAME` | `M-TEXT` | V25-ND |
| 32 | `col_af` | `RBG2025` | Raumtyp Bezug: Besiedlung (Gemeinden) (2025) Kennziffer | Settlement reference type, municipality code | `RBG2025` | `M-ID` | V25-ND |
| 33 | `col_ag` | `RBG_NAME` | Raumtyp Bezug: Besiedlung (Gemeinden) (2025) Name | Settlement reference type, municipality name | `RBG_NAME` | `M-TEXT` | V25-ND |
| 34 | `col_ah` | `RBV2025` | Raumtyp Bezug: Besiedlung (Gemeindeverbände) (2025) Kennziffer | Settlement reference type, association code | `RBV2025` | `M-ID` | V25-ND |
| 35 | `col_ai` | `RBV_NAME` | Raumtyp Bezug: Besiedlung (Gemeindeverbände) (2025) Name | Settlement reference type, association name | `RBV_NAME` | `M-TEXT` | V25-ND |
| 36 | `col_aj` | `RLG2025` | Raumtyp Bezug: Lage (Gemeinden) (2025) Kennziffer | Location reference type, municipality code | `RLG2025` | `M-ID` | V25-ND |
| 37 | `col_ak` | `RLG_NAME` | Raumtyp Bezug: Lage (Gemeinden) (2025) Name | Location reference type, municipality name | `RLG_NAME` | `M-TEXT` | V25-ND |
| 38 | `col_al` | `RLV2025` | Raumtyp Bezug: Lage (Gemeindeverbände) (2025) Kennziffer | Location reference type, association code | `RLV2025` | `M-ID` | V25-ND |
| 39 | `col_am` | `RLV_NAME` | Raumtyp Bezug: Lage (Gemeindeverbände) (2025) Name | Location reference type, association name | `RLV_NAME` | `M-TEXT` | V25-ND |
| 40 | `col_an` | `RS52025` | Regionalstatistischer Raumtyp Gemeindetyp 5 (Regio (2025) Kennziffer | Regional statistical municipality type 5 code | `RS52025` | `M-ID` | V25-ND |
| 41 | `col_ao` | `RS5_NAME` | Regionalstatistischer Raumtyp Gemeindetyp 5 (Regio (2025) Name | Regional statistical municipality type 5 name | `RS5_NAME` | `M-TEXT` | V25-ND |
| 42 | `col_ap` | `RSS2025` | Regionalstatistischer Raumtyp 17 (RegioStaR17) (2025) Kennziffer | RegioStaR17 code | `RSS2025` | `M-ID` | V25-ND |
| 43 | `col_aq` | `RSS_NAME` | Regionalstatistischer Raumtyp 17 (RegioStaR17) (2025) Name | RegioStaR17 name | `RSS_NAME` | `M-TEXT` | V25-ND |
| 44 | `col_ar` | `RS22025` | Regionalstatistischer Raumtyp 2 (RegioStaR2) (2025) Kennziffer | RegioStaR2 code | `RS22025` | `M-ID` | V25-ND |
| 45 | `col_as` | `RS2_NAME` | Regionalstatistischer Raumtyp 2 (RegioStaR2) (2025) Name | RegioStaR2 name | `RS2_NAME` | `M-TEXT` | V25-ND |
| 46 | `col_at` | `RS72025` | Regionalstatistischer Raumtyp 7 (RegioStaR7) (2025) Kennziffer | RegioStaR7 code | `RS72025` | `M-ID` | V25-ND |
| 47 | `col_au` | `RS7_NAME` | Regionalstatistischer Raumtyp 7 (RegioStaR7) (2025) Name | RegioStaR7 name | `RS7_NAME` | `M-TEXT` | V25-ND |
| 48 | `col_av` | `GSR2025` | Regionalstatistischer Raumtyp (RegioStaR) Stadtregionen (2025) Kennziffer | RegioStaR city-region code | `GSR2025` | `M-ID` | V25-ND |
| 49 | `col_aw` | `GSR_NAME` | Regionalstatistischer Raumtyp (RegioStaR) Stadtregionen (2025) Name | RegioStaR city-region name | `GSR_NAME` | `M-TEXT` | V25-ND |
| 50 | `col_ax` | `GTL2025` | Stadt- und Gemeindetyp (Bundesländer) (2025) Kennziffer | City/municipality type by state code | `GTL2025` | `M-ID` | V25-ND |
| 51 | `col_ay` | `GTL_NAME` | Stadt- und Gemeindetyp (Bundesländer) (2025) Name | City/municipality type by state name | `GTL_NAME` | `M-TEXT` | V25-ND |
| 52 | `col_az` | `GTD2025` | Stadt- und Gemeindetyp differenziert (2025) Kennziffer | Differentiated city/municipality type code | `GTD2025` | `M-ID` | V25-ND |
| 53 | `col_ba` | `GTD_NAME` | Stadt- und Gemeindetyp differenziert (2025) Name | Differentiated city/municipality type name | `GTD_NAME` | `M-TEXT` | V25-ND |
| 54 | `col_bb` | `GTO2025` | Stadt- und Gemeindetyp (West-Ost) (2025) Kennziffer | West–East city/municipality type code | `GTO2025` | `M-ID` | V25-ND |
| 55 | `col_bc` | `GTO_NAME` | Stadt- und Gemeindetyp (West-Ost) (2025) Name | West–East city/municipality type name | `GTO_NAME` | `M-TEXT` | V25-ND |
| 56 | `col_bd` | `GTU2025` | Stadt- und Gemeindetyp (2025) Kennziffer | City/municipality type code | `GTU2025` | `M-ID` | V25-ND |
| 57 | `col_be` | `GTU_NAME` | Stadt- und Gemeindetyp (2025) Name | City/municipality type name | `GTU_NAME` | `M-TEXT` | V25-ND |
| 58 | `col_bf` | `GVR2025` | Verdichtungsraum MKRO (2025) Kennziffer | MKRO densification-area code | `GVR2025` | `M-ID` | V25-ND |
| 59 | `col_bg` | `GVR_NAME` | Verdichtungsraum MKRO (2025) Name | MKRO densification-area name | `GVR_NAME` | `M-TEXT` | V25-ND |
| 60 | `col_bh` | `GWS2025` | Wachsen und Schrumpfen 2019-2024 (Gemeinden) Kennziffer | Municipality growth/shrinkage code, 2019–2024 | `GWS2025` | `M-ID` | V25-ND |
| 61 | `col_bi` | `GWS_NAME` | Wachsen und Schrumpfen 2019-2024 (Gemeinden) Name | Municipality growth/shrinkage name, 2019–2024 | `GWS_NAME` | `M-TEXT` | V25-ND |
| 62 | `col_bj` | `GZ22025` | Zentrale Orte (ja/nein) (2025) Kennziffer | Central-place categorical code | `GZ22025` | `M-CAT` | V25-ND |
| 63 | `col_bk` | `GZ2_NAME` | Zentrale Orte (ja/nein) (2025) Name | Central-place yes/no label | `GZ2_NAME` | `M-TEXT` | V25-ND |
| 64 | `col_bl` | `GZZ2025` | Zentralörtliche Einstufung (zusammengefasst) (2025) Kennziffer | Summarized central-place classification code | `GZZ2025` | `M-ID` | V25-ND |
| 65 | `col_bm` | `GZZ_NAME` | Zentralörtliche Einstufung (zusammengefasst) (2025) Name | Summarized central-place classification name | `GZZ_NAME` | `M-TEXT` | V25-ND |
| 66 | `col_bn` | `GZO2025` | Zentralörtliche Einstufung (2025) Kennziffer | Central-place classification code | `GZO2025` | `M-ID` | V25-ND |
| 67 | `col_bo` | `GZO_NAME` | Zentralörtliche Einstufung (2025) Name | Central-place classification name | `GZO_NAME` | `M-TEXT` | V25-ND |
| 68 | `col_bp` | `GGZ2025` | Zentralörtliche Funktion - Grundzentrum (2025) Kennziffer | Basic-centre function code | `GGZ2025` | `M-ID` | V25-ND |
| 69 | `col_bq` | `GGZ_NAME` | Zentralörtliche Funktion - Grundzentrum (2025) Name | Basic-centre function name | `GGZ_NAME` | `M-TEXT` | V25-ND |
| 70 | `col_br` | `GKF2025` | Zentralörtliche Funktion - keine (2025) Kennziffer | No central-place function code | `GKF2025` | `M-ID` | V25-ND |
| 71 | `col_bs` | `GKF_NAME` | Zentralörtliche Funktion - keine (2025) Name | No central-place function name | `GKF_NAME` | `M-TEXT` | V25-ND |
| 72 | `col_bt` | `GMZ2025` | Zentralörtliche Funktion - Mittelzentrum (2025) Kennziffer | Middle-centre function code | `GMZ2025` | `M-ID` | V25-ND |
| 73 | `col_bu` | `GMZ_NAME` | Zentralörtliche Funktion - Mittelzentrum (2025) Name | Middle-centre function name | `GMZ_NAME` | `M-TEXT` | V25-ND |
| 74 | `col_bv` | `GOZ2025` | Zentralörtliche Funktion - Oberzentrum (2025) Kennziffer | Upper-centre function code | `GOZ2025` | `M-ID` | V25-ND |
| 75 | `col_bw` | `GOZ_NAME` | Zentralörtliche Funktion - Oberzentrum (2025) Name | Upper-centre function name | `GOZ_NAME` | `M-TEXT` | V25-ND |
| 76 | `col_bx` | `KRS2025` | Kreise (2025) Kennziffer | District identifier | `KRS2025` → district FK | `DUP-ADM` / `M-DIST` | V25-ND |
| 77 | `col_by` | `KRS_NAME` | Kreise (2025) Name | District name | `KRS_NAME` via district | `DUP-ADM` / `D-TEXT` | V25-ND |
| 78 | `col_bz` | `Bez_KRS` | Kreise (2025) Bezeichnung | District classification | `Bez_KRS` → district | `DUP-ADM` / `D-CLASS` | V25-ND |

| 79 | `col_ca` | `AAB2025` | Arbeitsagenturbezirke (2025) Kennziffer | Employment-agency district code | `AAB2025` → `BbsrDistrict.AAB2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 80 | `col_cb` | `AAB_NAME` | Arbeitsagenturbezirke (2025) Name | Employment-agency district name | `AAB_NAME` | `DUP-GREF-D` / `D-TEXT` / `CMP-AAB` | V25-ND |
| 81 | `col_cc` | `KAM2025` | Arbeitsmarktregionen (2025) Kennziffer | Labour-market region code | `KAM2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 82 | `col_cd` | `KAM_NAME` | Arbeitsmarktregionen (2025) Name | Labour-market region name | `KAM_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 83 | `col_ce` | `KBN2025` | Braunkohlereviere (auch nicht förderfähige) (2025) Kennziffer | Lignite region code, including non-eligible regions | `KBN2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 84 | `col_cf` | `KBN_NAME` | Braunkohlereviere (auch nicht förderfähige) (2025) Name | Lignite region name, including non-eligible regions | `KBN_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 85 | `col_cg` | `KBK2025` | Braunkohlereviere (2025) Kennziffer | Lignite region code | `KBK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 86 | `col_ch` | `KBK_NAME` | Braunkohlereviere (2025) Name | Lignite region name | `KBK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 87 | `col_ci` | `BND2025` | Bund (2025) Kennziffer | Federal-level code | `BND2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 88 | `col_cj` | `BND_NAME` | Bund (2025) Name | Federal-level name | `BND_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 89 | `col_ck` | `BLD2025` | Bundesländer (2025) Kennziffer | Federal-state code | `BLD2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 90 | `col_cl` | `BLD_NAME` | Bundesländer (2025) Name | Federal-state name | `BLD_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 91 | `col_cm` | `GR22025` | GRW-Fördergebiete (ja/nein) (2025) Kennziffer | GRW funding-area yes/no code | `GR22025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 92 | `col_cn` | `GR2_NAME` | GRW-Fördergebiete (ja/nein) (2025) Name | GRW funding-area yes/no label | `GR2_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 93 | `col_co` | `GRW2025` | GRW-Fördergebiete (2025) Kennziffer | GRW funding-area code | `GRW2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 94 | `col_cp` | `GRW_NAME` | GRW-Fördergebiete (2025) Name | GRW funding-area name | `GRW_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 95 | `col_cq` | `SLK2025` | Kreisfreie Stadt / Landkreis (2025) Kennziffer | Independent city/district code | `SLK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 96 | `col_cr` | `SLK_NAME` | Kreisfreie Stadt / Landkreis (2025) Name | Independent city/district name | `SLK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 97 | `col_cs` | `KKR2025` | Kreisregionen (2025) Kennziffer | District-region code | `KKR2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 98 | `col_ct` | `KKR_NAME` | Kreisregionen (2025) Name | District-region name | `KKR_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 99 | `col_cu` | `BLG2025` | Ländergruppen (2025) Kennziffer | State-group code | `BLG2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 100 | `col_cv` | `BLG_NAME` | Ländergruppen (2025) Name | State-group name | `BLG_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 101 | `col_cw` | `N2D2025` | NUTS2 - Deutschland (2025) Kennziffer | Germany NUTS level 2 code | `N2D2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 102 | `col_cx` | `N2D_NAME` | NUTS2 - Deutschland (2025) Name | Germany NUTS level 2 name | `N2D_NAME` | `DUP-GREF-D` / `D-TEXT` / `CMP-N2D` | V25-ND |
| 103 | `col_cy` | `N3D2025` | NUTS3 - Deutschland (2025) Kennziffer | Germany NUTS level 3 code | `N3D2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 104 | `col_cz` | `N3D_NAME` | NUTS3 - Deutschland (2025) Name | Germany NUTS level 3 name | `N3D_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 105 | `col_da` | `KRO2025` | Raumordnungsregionen (2025) Kennziffer | Spatial-planning region code | `KRO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 106 | `col_db` | `KRO_NAME` | Raumordnungsregionen (2025) Name | Spatial-planning region name | `KRO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 107 | `col_dc` | `RLK2025` | Raumtyp Bezug: Lage (Kreise) (2025) Kennziffer | District location reference type code | `RLK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 108 | `col_dd` | `RLK_NAME` | Raumtyp Bezug: Lage (Kreise) (2025) Name | District location reference type name | `RLK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 109 | `col_de` | `RBZ2025` | Regierungsbezirke (2025) Kennziffer | Government-district code | `RBZ2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 110 | `col_df` | `RBZ_NAME` | Regierungsbezirke (2025) Name | Government-district name | `RBZ_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 111 | `col_dg` | `KTL2025` | Siedlungsstruktureller Kreistyp (Bundesländer) (2025) Kennziffer | Settlement-structural district type by state code | `KTL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 112 | `col_dh` | `KTL_NAME` | Siedlungsstruktureller Kreistyp (Bundesländer) (2025) Name | Settlement-structural district type by state name | `KTL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 113 | `col_di` | `KTD2025` | Siedlungsstruktureller Kreistyp (differenziert) (2025) Kennziffer | Differentiated settlement-structural district type code | `KTD2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 114 | `col_dj` | `KTD_NAME` | Siedlungsstruktureller Kreistyp (differenziert) (2025) Name | Differentiated settlement-structural district type name | `KTD_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 115 | `col_dk` | `KTK2025` | Siedlungsstruktureller Kreistyp (kompakt) (2025) Kennziffer | Compact settlement-structural district type code | `KTK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 116 | `col_dl` | `KTK_NAME` | Siedlungsstruktureller Kreistyp (kompakt) (2025) Name | Compact settlement-structural district type name | `KTK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 117 | `col_dm` | `KTO2025` | Siedlungsstruktureller Kreistyp (West-Ost) (2025) Kennziffer | West–East settlement-structural district type code | `KTO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 118 | `col_dn` | `KTO_NAME` | Siedlungsstruktureller Kreistyp (West-Ost) (2025) Name | West–East settlement-structural district type name | `KTO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 119 | `col_do` | `KTU2025` | Siedlungsstruktureller Kreistyp (2025) Kennziffer | Settlement-structural district type code | `KTU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 120 | `col_dp` | `KTU_NAME` | Siedlungsstruktureller Kreistyp (2025) Name | Settlement-structural district type name | `KTU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 121 | `col_dq` | `RTL2025` | Siedlungsstruktureller Regionstyp (Bundesländer) (2025) Kennziffer | Settlement-structural region type by state code | `RTL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 122 | `col_dr` | `RTL_NAME` | Siedlungsstruktureller Regionstyp (Bundesländer) (2025) Name | Settlement-structural region type by state name | `RTL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 123 | `col_ds` | `RTO2025` | Siedlungsstruktureller Regionstyp (West-Ost) (2025) Kennziffer | West–East settlement-structural region type code | `RTO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 124 | `col_dt` | `RTO_NAME` | Siedlungsstruktureller Regionstyp (West-Ost) (2025) Name | West–East settlement-structural region type name | `RTO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 125 | `col_du` | `RTU2025` | Siedlungsstruktureller Regionstyp (2025) Kennziffer | Settlement-structural region type code | `RTU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 126 | `col_dv` | `RTU_NAME` | Siedlungsstruktureller Regionstyp (2025) Name | Settlement-structural region type name | `RTU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 127 | `col_dw` | `SAM2025` | Siedlungsstruktureller Typ (Arbeitsmarktregionen) (2025) Kennziffer | Settlement-structural type by labour-market region code | `SAM2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 128 | `col_dx` | `SAM_NAME` | Siedlungsstruktureller Typ (Arbeitsmarktregionen) (2025) Name | Settlement-structural type by labour-market region name | `SAM_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 129 | `col_dy` | `SLT2025` | Stadt- Land Typologie (Eurostat) (2025) Kennziffer | Eurostat urban-rural typology code | `SLT2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 130 | `col_dz` | `SLT_NAME` | Stadt- Land Typologie (Eurostat) (2025) Name | Eurostat urban-rural typology name | `SLT_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 131 | `col_ea` | `KSL2025` | Städtischer-Ländlicher Raum (Bundesländer) (2025) Kennziffer | Urban-rural space by state code | `KSL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 132 | `col_eb` | `KSL_NAME` | Städtischer-Ländlicher Raum (Bundesländer) (2025) Name | Urban-rural space by state name | `KSL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 133 | `col_ec` | `KSO2025` | Städtischer-Ländlicher Raum (West-Ost) (2025) Kennziffer | West–East urban-rural space code | `KSO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 134 | `col_ed` | `KSO_NAME` | Städtischer-Ländlicher Raum (West-Ost) (2025) Name | West–East urban-rural space name | `KSO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 135 | `col_ee` | `KSU2025` | Städtischer-Ländlicher Raum (2025) Kennziffer | Urban-rural space code | `KSU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 136 | `col_ef` | `KSU_NAME` | Städtischer-Ländlicher Raum (2025) Name | Urban-rural space name | `KSU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 137 | `col_eg` | `TH32025` | Thünen-Typologie: Typen ländlicher Räume (3) (2025) Kennziffer | Thünen rural-area type 3 code | `TH32025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 138 | `col_eh` | `TH3_NAME` | Thünen-Typologie: Typen ländlicher Räume (3) (2025) Name | Thünen rural-area type 3 name | `TH3_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 139 | `col_ei` | `TH52025` | Thünen-Typologie: Typen ländlicher Räume (5) (2025) Kennziffer | Thünen rural-area type 5 code | `TH52025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 140 | `col_ej` | `TH5_NAME` | Thünen-Typologie: Typen ländlicher Räume (5) (2025) Name | Thünen rural-area type 5 name | `TH5_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 141 | `col_ek` | `AAV2025` | Vergleichstypen der Arbeitsagenturbezirke (2025) Kennziffer | Employment-agency comparison type code | `AAV2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 142 | `col_el` | `AAV_NAME` | Vergleichstypen der Arbeitsagenturbezirke (2025) Name | Employment-agency comparison type name | `AAV_NAME` | `DUP-GREF-D` / `D-TEXT` / `CMP-AAV` | V25-ND |
| 143 | `col_em` | `AWS2025` | Wachsen und Schrumpfen 2019-2024 (Arbeitsmarktregionen) Kennziffer | Labour-market-region growth/shrinkage code, 2019–2024 | `AWS2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 144 | `col_en` | `AWS_NAME` | Wachsen und Schrumpfen 2019-2024 (Arbeitsmarktregionen) Name | Labour-market-region growth/shrinkage name, 2019–2024 | `AWS_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 145 | `col_eo` | `KWS2025` | Wachsen und Schrumpfen 2019-2024 (Kreise) Kennziffer | District growth/shrinkage code, 2019–2024 | `KWS2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 146 | `col_ep` | `KWS_NAME` | Wachsen und Schrumpfen 2019-2024 (Kreise) Name | District growth/shrinkage name, 2019–2024 | `KWS_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 147 | `col_eq` | `KWB2025` | West-Ost (ohne Berlin) (2025) Kennziffer | West–East code excluding Berlin | `KWB2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 148 | `col_er` | `KWB_NAME` | West-Ost (ohne Berlin) (2025) Name | West–East name excluding Berlin | `KWB_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 149 | `col_es` | `KWO2025` | West-Ost (2025) Kennziffer | West–East code | `KWO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 150 | `col_et` | `KWO_NAME` | West-Ost (2025) Name | West–East name | `KWO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |

## `Kreisreferenz` — 76 fields

`Kreisreferenz` is the canonical district-grain source in the candidate model.
Its positions 5–76 correspond to `Gemeindereferenz` positions 79–150. The
corresponding source values remain in both RAW worksheets; the candidate target
stores the district attribute once after the pending exact-versus-normalized
field comparison is resolved.

| Pos | RAW | Original source field | Original German description | English meaning | Proposed clearer name / target | Rule | Version |
|---:|---|---|---|---|---|---|---|
| 1 | `col_a` | `KRS2025` | Kreise (2025) Kennziffer | District identifier | `KRS2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 2 | `col_b` | `KRS_NAME` | Kreise (2025) Name | District name | `KRS_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 3 | `col_c` | `bev25` | Einwohner 2025 | District population, 2025 | `Population2025` | `D-NUM` | V25-ND |
| 4 | `col_d` | `fl25` | Fläche 2025 in km² | District area, 2025, km² | `fl25` (optional alias `AreaKm2_2025`) | `D-AREA` | V25-ND |
| 5 | `col_e` | `AAB2025` | Arbeitsagenturbezirke (2025) Kennziffer | Employment-agency district code | `AAB2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 6 | `col_f` | `AAB_NAME` | Arbeitsagenturbezirke (2025) Name | Employment-agency district name | `AAB_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 7 | `col_g` | `KAM2025` | Arbeitsmarktregionen (2025) Kennziffer | Labour-market region code | `KAM2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 8 | `col_h` | `KAM_NAME` | Arbeitsmarktregionen (2025) Name | Labour-market region name | `KAM_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 9 | `col_i` | `KBN2025` | Braunkohlereviere (auch nicht förderfähige) (2025) Kennziffer | Lignite region code, including non-eligible regions | `KBN2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 10 | `col_j` | `KBN_NAME` | Braunkohlereviere (auch nicht förderfähige) (2025) Name | Lignite region name, including non-eligible regions | `KBN_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 11 | `col_k` | `KBK2025` | Braunkohlereviere (2025) Kennziffer | Lignite region code | `KBK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 12 | `col_l` | `KBK_NAME` | Braunkohlereviere (2025) Name | Lignite region name | `KBK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 13 | `col_m` | `BND2025` | Bund (2025) Kennziffer | Federal-level code | `BND2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 14 | `col_n` | `BND_NAME` | Bund (2025) Name | Federal-level name | `BND_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 15 | `col_o` | `BLD2025` | Bundesländer (2025) Kennziffer | Federal-state code | `BLD2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 16 | `col_p` | `BLD_NAME` | Bundesländer (2025) Name | Federal-state name | `BLD_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 17 | `col_q` | `GR22025` | GRW-Fördergebiete (ja/nein) (2025) Kennziffer | GRW funding-area yes/no code | `GR22025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 18 | `col_r` | `GR2_NAME` | GRW-Fördergebiete (ja/nein) (2025) Name | GRW funding-area yes/no label | `GR2_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 19 | `col_s` | `GRW2025` | GRW-Fördergebiete (2025) Kennziffer | GRW funding-area code | `GRW2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 20 | `col_t` | `GRW_NAME` | GRW-Fördergebiete (2025) Name | GRW funding-area name | `GRW_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 21 | `col_u` | `SLK2025` | Kreisfreie Stadt / Landkreis (2025) Kennziffer | Independent city/district code | `SLK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 22 | `col_v` | `SLK_NAME` | Kreisfreie Stadt / Landkreis (2025) Name | Independent city/district name | `SLK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 23 | `col_w` | `KKR2025` | Kreisregionen (2025) Kennziffer | District-region code | `KKR2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 24 | `col_x` | `KKR_NAME` | Kreisregionen (2025) Name | District-region name | `KKR_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 25 | `col_y` | `BLG2025` | Ländergruppen (2025) Kennziffer | State-group code | `BLG2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 26 | `col_z` | `BLG_NAME` | Ländergruppen (2025) Name | State-group name | `BLG_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 27 | `col_aa` | `N2D2025` | NUTS2 - Deutschland (2025) Kennziffer | Germany NUTS level 2 code | `N2D2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 28 | `col_ab` | `N2D_NAME` | NUTS2 - Deutschland (2025) Name | Germany NUTS level 2 name | `N2D_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 29 | `col_ac` | `N3D2025` | NUTS3 - Deutschland (2025) Kennziffer | Germany NUTS level 3 code | `N3D2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 30 | `col_ad` | `N3D_NAME` | NUTS3 - Deutschland (2025) Name | Germany NUTS level 3 name | `N3D_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 31 | `col_ae` | `KRO2025` | Raumordnungsregionen (2025) Kennziffer | Spatial-planning region code | `KRO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 32 | `col_af` | `KRO_NAME` | Raumordnungsregionen (2025) Name | Spatial-planning region name | `KRO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 33 | `col_ag` | `RLK2025` | Raumtyp Bezug: Lage (Kreise) (2025) Kennziffer | District location reference type code | `RLK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 34 | `col_ah` | `RLK_NAME` | Raumtyp Bezug: Lage (Kreise) (2025) Name | District location reference type name | `RLK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 35 | `col_ai` | `RBZ2025` | Regierungsbezirke (2025) Kennziffer | Government-district code | `RBZ2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 36 | `col_aj` | `RBZ_NAME` | Regierungsbezirke (2025) Name | Government-district name | `RBZ_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 37 | `col_ak` | `KTL2025` | Siedlungsstruktureller Kreistyp (Bundesländer) (2025) Kennziffer | Settlement-structural district type by state code | `KTL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 38 | `col_al` | `KTL_NAME` | Siedlungsstruktureller Kreistyp (Bundesländer) (2025) Name | Settlement-structural district type by state name | `KTL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 39 | `col_am` | `KTD2025` | Siedlungsstruktureller Kreistyp (differenziert) (2025) Kennziffer | Differentiated settlement-structural district type code | `KTD2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 40 | `col_an` | `KTD_NAME` | Siedlungsstruktureller Kreistyp (differenziert) (2025) Name | Differentiated settlement-structural district type name | `KTD_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 41 | `col_ao` | `KTK2025` | Siedlungsstruktureller Kreistyp (kompakt) (2025) Kennziffer | Compact settlement-structural district type code | `KTK2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 42 | `col_ap` | `KTK_NAME` | Siedlungsstruktureller Kreistyp (kompakt) (2025) Name | Compact settlement-structural district type name | `KTK_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 43 | `col_aq` | `KTO2025` | Siedlungsstruktureller Kreistyp (West-Ost) (2025) Kennziffer | West–East settlement-structural district type code | `KTO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 44 | `col_ar` | `KTO_NAME` | Siedlungsstruktureller Kreistyp (West-Ost) (2025) Name | West–East settlement-structural district type name | `KTO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 45 | `col_as` | `KTU2025` | Siedlungsstruktureller Kreistyp (2025) Kennziffer | Settlement-structural district type code | `KTU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 46 | `col_at` | `KTU_NAME` | Siedlungsstruktureller Kreistyp (2025) Name | Settlement-structural district type name | `KTU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 47 | `col_au` | `RTL2025` | Siedlungsstruktureller Regionstyp (Bundesländer) (2025) Kennziffer | Settlement-structural region type by state code | `RTL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 48 | `col_av` | `RTL_NAME` | Siedlungsstruktureller Regionstyp (Bundesländer) (2025) Name | Settlement-structural region type by state name | `RTL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 49 | `col_aw` | `RTO2025` | Siedlungsstruktureller Regionstyp (West-Ost) (2025) Kennziffer | West–East settlement-structural region type code | `RTO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 50 | `col_ax` | `RTO_NAME` | Siedlungsstruktureller Regionstyp (West-Ost) (2025) Name | West–East settlement-structural region type name | `RTO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 51 | `col_ay` | `RTU2025` | Siedlungsstruktureller Regionstyp (2025) Kennziffer | Settlement-structural region type code | `RTU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 52 | `col_az` | `RTU_NAME` | Siedlungsstruktureller Regionstyp (2025) Name | Settlement-structural region type name | `RTU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 53 | `col_ba` | `SAM2025` | Siedlungsstruktureller Typ (Arbeitsmarktregionen) (2025) Kennziffer | Settlement-structural type by labour-market region code | `SAM2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 54 | `col_bb` | `SAM_NAME` | Siedlungsstruktureller Typ (Arbeitsmarktregionen) (2025) Name | Settlement-structural type by labour-market region name | `SAM_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 55 | `col_bc` | `SLT2025` | Stadt- Land Typologie (Eurostat) (2025) Kennziffer | Eurostat urban-rural typology code | `SLT2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 56 | `col_bd` | `SLT_NAME` | Stadt- Land Typologie (Eurostat) (2025) Name | Eurostat urban-rural typology name | `SLT_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 57 | `col_be` | `KSL2025` | Städtischer-Ländlicher Raum (Bundesländer) (2025) Kennziffer | Urban-rural space by state code | `KSL2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 58 | `col_bf` | `KSL_NAME` | Städtischer-Ländlicher Raum (Bundesländer) (2025) Name | Urban-rural space by state name | `KSL_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 59 | `col_bg` | `KSO2025` | Städtischer-Ländlicher Raum (West-Ost) (2025) Kennziffer | West–East urban-rural space code | `KSO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 60 | `col_bh` | `KSO_NAME` | Städtischer-Ländlicher Raum (West-Ost) (2025) Name | West–East urban-rural space name | `KSO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 61 | `col_bi` | `KSU2025` | Städtischer-Ländlicher Raum (2025) Kennziffer | Urban-rural space code | `KSU2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 62 | `col_bj` | `KSU_NAME` | Städtischer-Ländlicher Raum (2025) Name | Urban-rural space name | `KSU_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 63 | `col_bk` | `TH32025` | Thünen-Typologie: Typen ländlicher Räume (3) (2025) Kennziffer | Thünen rural-area type 3 code | `TH32025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 64 | `col_bl` | `TH3_NAME` | Thünen-Typologie: Typen ländlicher Räume (3) (2025) Name | Thünen rural-area type 3 name | `TH3_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 65 | `col_bm` | `TH52025` | Thünen-Typologie: Typen ländlicher Räume (5) (2025) Kennziffer | Thünen rural-area type 5 code | `TH52025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 66 | `col_bn` | `TH5_NAME` | Thünen-Typologie: Typen ländlicher Räume (5) (2025) Name | Thünen rural-area type 5 name | `TH5_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 67 | `col_bo` | `AAV2025` | Vergleichstypen der Arbeitsagenturbezirke (2025) Kennziffer | Employment-agency comparison type code | `AAV2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 68 | `col_bp` | `AAV_NAME` | Vergleichstypen der Arbeitsagenturbezirke (2025) Name | Employment-agency comparison type name | `AAV_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 69 | `col_bq` | `AWS2025` | Wachsen und Schrumpfen 2019-2024 (Arbeitsmarktregionen) Kennziffer | Labour-market-region growth/shrinkage code, 2019–2024 | `AWS2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 70 | `col_br` | `AWS_NAME` | Wachsen und Schrumpfen 2019-2024 (Arbeitsmarktregionen) Name | Labour-market-region growth/shrinkage name, 2019–2024 | `AWS_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 71 | `col_bs` | `KWS2025` | Wachsen und Schrumpfen 2019-2024 (Kreise) Kennziffer | District growth/shrinkage code, 2019–2024 | `KWS2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 72 | `col_bt` | `KWS_NAME` | Wachsen und Schrumpfen 2019-2024 (Kreise) Name | District growth/shrinkage name, 2019–2024 | `KWS_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 73 | `col_bu` | `KWB2025` | West-Ost (ohne Berlin) (2025) Kennziffer | West–East code excluding Berlin | `KWB2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 74 | `col_bv` | `KWB_NAME` | West-Ost (ohne Berlin) (2025) Name | West–East name excluding Berlin | `KWB_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |
| 75 | `col_bw` | `KWO2025` | West-Ost (2025) Kennziffer | West–East code | `KWO2025` | `DUP-GREF-D` / `D-ID` | V25-ND |
| 76 | `col_bx` | `KWO_NAME` | West-Ost (2025) Name | West–East name | `KWO_NAME` | `DUP-GREF-D` / `D-TEXT` | V25-ND |

## `Metropolregionen` — 4 fields

| Pos | RAW | Original source field | Original German description | English meaning | Proposed clearer name / target | Rule | Version |
|---:|---|---|---|---|---|---|---|
| 1 | `col_a` | `KRS2025` | Kreise (2025) Kennziffer | District identifier | `KRS2025` foreign key | `REL-KRS` | V25-ND |
| 2 | `col_b` | `KRS_NAME` | Kreise (2025) Name | District name | Source validation text; canonical name via FK | `REL-KRS` | V25-ND |
| 3 | `col_c` | `KMR2025` | Metropolregionen (2025) Kennziffer | Metropolitan-region code | `RegionCode` with `RegionType='Metropolregion'` | `REL-METRO` | V25-ND |
| 4 | `col_d` | `KMR_NAME` | Metropolregionen (2025) Name | Metropolitan-region name | `RegionName` with `RegionType='Metropolregion'` | `REL-METRO` | V25-ND |

Verified evidence is 448 source rows covering 400 distinct districts: 296 are
genuine memberships and 152 are the metropolitan `NO_REGION` pair. The source
relationship is many-to-many in the analytical sense and must not be flattened
into one district column.

## `Grenzregionen` — 4 fields

| Pos | RAW | Original source field | Original German description | English meaning | Proposed clearer name / target | Rule | Version |
|---:|---|---|---|---|---|---|---|
| 1 | `col_a` | `KRS2025` | Kreise (2025) Kennziffer | District identifier | `KRS2025` foreign key | `REL-KRS` | V25-ND |
| 2 | `col_b` | `KRS_NAME` | Kreise (2025) Name | District name | Source validation text; canonical name via FK | `REL-KRS` | V25-ND |
| 3 | `col_c` | `KGN2024` | Grenzregionen - Nachbarländer (2025) Kennziffer | Neighbour-country border-region code | `RegionCode` with `RegionType='Grenzregion'`; retain original `KGN2024` in lineage | `REL-BORDER` | V25-ND |
| 4 | `col_d` | `KGN_NAME` | Grenzregionen - Nachbarländer (2025) Name | Neighbour-country border-region name | `RegionName` with `RegionType='Grenzregion'` | `REL-BORDER` | V25-ND |

Verified evidence is 408 source rows covering 400 distinct districts: 95 are
genuine memberships and 313 are the border `NO_REGION` pair. The source field is
named `KGN2024` although its row-2 description refers to the 2025 territorial
status; this discrepancy is preserved and not silently renamed in RAW.

### Verified comparison-only name rules

The completed source comparison covers all 10,949 `Gemeindereferenz` Data rows.
The values below are examples of the exact source text; the counts are the
complete comparison result, not a sample:

| Field | `Gemeindereferenz` source value | `Kreisreferenz` source value | Result |
|---|---|---|---|
| `AAB_NAME` | `Braunschweig  Goslar` (`U+0096`) | `Braunschweig – Goslar` (`U+2013`) | 8,854 exact; 2,095 dash-character-only |
| `N2D_NAME` | `Tübingen` | ` Tübingen` (leading `U+0020`) | 10,694 exact; 255 whitespace-only |
| `AAV_NAME` | `großstädtische Bezirke mit überdurchschnittlicher Arbeitslosigkeit und hohen Anteilen der Großbetriebe` | the same value plus one trailing `U+0020` | 10,949 whitespace-only |

The related code mismatch count is zero for each field. The comparison function
is Unicode NFC, the observed `U+0096` to `U+2013` replacement for `AAB_NAME`,
and whitespace-run collapse plus boundary trimming. It is non-reversible and
comparison-only. Both original values, including whitespace and control
characters, remain in RAW; no geographic key is normalized.

### Verified numeric and region evidence

`bev25` is a parseable integer in all 10,949 municipality rows and all 400
district rows, with maximum seven integer digits and no conversion failures.
`fl25` is parseable in all relevant Data rows in the offline source profile.
Observed source text reaches 17 decimal places in municipality rows
(`0.56000000000000005`) and 15 in district rows (`2083.5300000000002`), with
maximum integer digits of 3 and 4, respectively. The supplied strict stage-01
evidence records zero numeric/precision failures and `decimal(21,17) = PASS`,
with 131 exact district matches and 269 source-value differences. The strict
numeric preservation result is `PASS`; it does not establish exact district
aggregate equality. The candidate typed minimum remains proposed, not approved.
Stage 01 has already been executed and validated by the retained `30.csv`
through `32.csv` exports; typed promotion and typed lineage approval remain
pending. Original municipality and district text remains independent in RAW.

The exact region rows are retained. `Metropolregionen` has 448 source rows,
including 152 `KMR2025='999'` / `KMR_NAME='keine Metropolregion'` `NO_REGION`
rows and 296 genuine memberships. `Grenzregionen` has 408 source rows,
including 313 `KGN2024='99'` / `KGN_NAME='keine Grenzregion'` `NO_REGION` rows
and 95 genuine memberships. The proposed `MembershipStatus` keeps every row
traceable while excluding `NO_REGION` rows from actual membership counts.
NULL/blank/unknown values are review conditions, not no-region values. Across
both worksheets there are 400 distinct district identifiers in each, 856 total
source rows, 391 genuine memberships, and 465 `NO_REGION` rows; multiple
membership relationships remain preserved.

The supplied strict stage-01 evidence (`sql/test/30.csv`, `31.csv`, `32.csv`,
plus the SSMS source/worksheet screenshot) records `SourceFileId = 5`, 3/3
worksheet groups `PASS`, 22,298 area source rows, zero NULL/blank values, zero
numeric conversion failures, zero precision-loss failures, and
`decimal(21,17) = PASS`. The district comparison is 131 exact matches and 269
source-value differences across 400 rows, with zero invalid/missing rows and
maximum absolute difference `0.00000000000020600`. Regional cardinality is
`PASS`: 856 source rows, 391 genuine memberships, 465 `NO_REGION` rows, 301 covered
districts, 90 extra naive-join rows, population overcount `24934121`, and exact
area overcount `66209.28000000000019600`.

### Recorded validation stage 02 evidence

Stage 02 was executed successfully against the complete BBSR field/domain
profile. The retained evidence is `sql/test/33.csv` (250 field profiles),
`sql/test/34.csv` (source-version verification), and `sql/test/35.csv` (the
complete distinct-value domain export).

| Stage 02 result | Status | Evidence |
|---|---|---|
| Execution | `SUCCESS` | Corrected script 02 completed and produced all result sets |
| Source version | `PASS` | `SourceFileId = 5`; exactly one matching source version |
| Field coverage | `PASS` | 250/250 source field positions profiled |
| Candidate type safety | `PASS` | 250/250 profiles passed row, presence, length, and candidate numeric-safety checks |
| Total source field occurrences | 1,851,358 | 250 profile rows |
| NULL occurrences | 21,862 | 250 profile rows |
| Non-NULL occurrences | 1,829,496 | Total occurrences minus NULL occurrences |
| Explicit blank values | 0 | 250 profile rows |
| Reported numeric conversion failures | 0 | Candidate `bev25`/`fl25` profiles |
| Distinct-value domain export | 156,461 rows | Complete `35.csv` export |
| Domain review | `PENDING_REVIEW` | All 250 profiles retain the pending domain status |

The stage-02 result is a safety and coverage result, not semantic approval of
the source domains. The following mappings correct the earlier Boolean-risk
wording:

| Source field | Worksheets/position | Observed domain evidence | Required mapping |
|---|---|---|---|
| `BWK_multi` | `Administrativ` and `Gemeindereferenz (inkl. Kreise)`, position 10 | Each worksheet has 18 non-NULL values and 10,931 NULL values; observed non-NULL text includes `023`, `042`, and `259` | Preserve as original text with leading zeros; do not model as Boolean |
| `PLZ_multi` | `Administrativ` and `Gemeindereferenz (inkl. Kreise)`, position 8 | Observed values are `0` and `1` | Preserve as categorical source text; do not cast to Boolean without documented semantic justification |
| `GZ22025` | `Gemeindereferenz (inkl. Kreise)`, position 62 | Observed categorical codes are `1` and `4` | Preserve as categorical source text; do not cast to Boolean without documented semantic justification |

All source numeric values remain exact. No rounding, truncation, tolerance,
Boolean coercion, or source-value repair is authorized by stage 02. Domain
semantics and any typed promotion remain `PENDING_REVIEW`.

### Recorded validation stage 03 evidence

Stage 03 completed successfully in SSMS. The retained exports are
`sql/test/40.csv` through `sql/test/50.csv`, for `SourceFileId = 5` and
SHA-256 `083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

| Stage 03 result | Status/value |
|---|---|
| Regional worksheet coverage | `PASS`; `Metropolregionen` 448 rows / 400 districts and `Grenzregionen` 408 rows / 400 districts |
| Exact special-code classification | `PASS`; metropolitan `NO_REGION` 152, border `NO_REGION` 313, unknown or mismatched rows 0 |
| Genuine memberships | `PASS`; metropolitan 296 rows / 248 districts, border 95 rows / 87 districts, 391 total; all 391 exported rows cross-checked against the code/name domain |
| Multiple memberships | `PASS`; metropolitan 46 districts / maximum 3, border 8 / maximum 2 |
| Region code/name domain | `PASS`; 25 distinct combinations, 15 metropolitan and 10 border; all source frequencies reconcile to 856 rows; no conflicts |
| `KGN2024` domain | `PASS`; `10,20,30,40,50,60,70,80,90,99`; unknown values 0 |
| Uniqueness | `PASS`; duplicate source coordinates 0, duplicate membership tuples 0, code/name conflicts 0, unknown region rows 0 |
| Non-region-field `99` occurrences | 24,628 occurrences in unrelated BBSR source fields; not regional `NO_REGION` classifications or validation failures |
| Source headers and metadata | `PASS`; preserve original `KGN2024` and its separate 2025 metadata description |

Stage 03 status is `PASS (SSMS runtime verified)`. Stage 01 remains `PASS`;
Stage 02 technical safety remains `PASS` for all 250 profiles, while domain
semantics remain `PENDING_REVIEW`. The profile validates candidate safety and
coverage; it does not approve shortened string widths or final SQL types.

### Recorded validation stage 04 evidence

Stage 04 completed successfully in SSMS. The retained evidence is the
14-result-set export set `sql/test/51.csv` through `sql/test/64.csv`, for
`SourceFileId = 5` and registered SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
The SHA result is a registry equality check, not a recomputation of the
workbook SHA-256.

| Stage 04 result | Status/value |
|---|---|
| Execution context and source identity | `PASS`; `SourceFileId = 5`; registered SHA equality `PASS` |
| Worksheet catalog | `PASS`; expected 6, actual 6, all 6 ordinal/name pairs correct, missing/unexpected 0, duplicate IDs/ordinals/names 0 |
| Worksheet catalog details | `PASS`; all six worksheet details |
| RAW coverage | `PASS`; 23,178 RAW rows, 23,154 Data rows, six worksheets, unexpected worksheet rows 0 |
| Tabular source positions | `PASS`; 250 positions and 150 physical RAW positional columns |
| Source-coordinate duplicates | `PASS`; 0 |
| RAW lineage | `PASS`; 23,178 rows checked and all 15 reported error indicators 0 |
| `Nutzungshinweise` | `PASS`; 14 rows, 10 `Metadata` and 4 `Blank`; all 14 have `ReferenceDate = 2025-12-31` |
| Five tabular worksheet dates | `PASS`; `ReferenceDate` remains `NULL`; no date inferred or filled |
| Source date evidence | `PASS`; `Gebietsstand 31.12.2025` / `2025-12-31` and `Stand 11.09.2026` / `2026-09-11` |
| Metadata details | 2 date-evidence rows `PASS`; 8 unrelated descriptive metadata rows are expected `REVIEW` |
| `SourceRowKind` groups | `PASS`; 17 grouped results reconcile exactly to 23,178 RAW rows |

The current evidence supersedes the old narrative count of 15 metadata rows:
the verified classification is 10 `Metadata` plus 4 `Blank` rows. The old
count is retained as a historical discrepancy, supported as outdated by the
Stage 04 row-kind totals, the 14-row sheet coverage, and the all-14-row date
checks. Stage 04 status is `PASS (SSMS runtime verified)`.

## `Nutzungshinweise` metadata coverage

`Nutzungshinweise` has no row-1 field-code header. Its one positional source
column is `raw.BbsrRows.col_a`; all 14 rows are retained with `RowKind` metadata
or blank as recorded by the reader. The following is the explicit metadata
disposition:

| Source rows | Source content/disposition | Candidate target |
|---|---|---|
| A1 | `Raumgliederungssystem des Bundesinstituts für Bau-, Stadt- und Raumforschung (BBSR) zum Gebietsstand 31.12.2025` | `ctl.SourceWorksheets.ReferenceDate = 2025-12-31` only where the existing control contract permits; source text remains RAW |
| A2 | `Stand 11.09.2026` | `ctl.SourceWorksheets.MetadataNotes` / source-version note; not used as a row-level reference date |
| A3, A6, A9, A12 | Blank source cells | RAW presence mask/blank state; no typed value |
| A4–A5 | Explanatory text and BBSR URL | `ctl.SourceWorksheets.MetadataNotes` plus RAW lineage |
| A7 | Data license text | `ctl.SourceWorksheets.MetadataNotes` plus RAW lineage |
| A8 | Recommended citation | `ctl.SourceFiles.SourceVersionNote` / metadata note plus RAW lineage |
| A10–A11 | Destatis administrative basis and URL | `ctl.SourceWorksheets.MetadataNotes` plus RAW lineage |
| A13–A14 | Contact text and email | `ctl.SourceWorksheets.MetadataNotes` plus RAW lineage |

This is not a seventh analytical table. The metadata sheet is accounted for in
the existing control/RAW contract and remains available for exact source
lineage.

## Coverage and validation report

| Measure | Result | Interpretation |
|---|---:|---|
| Total tabular source fields reviewed | 250 | 16 + 150 + 76 + 4 + 4 |
| Candidate mapped fields | 250 | Every field has a target, relationship, or explicit metadata disposition |
| Unmapped fields | 0 | No source field is silently discarded |
| Fields requiring further investigation | 250 | Domain semantics remain `PENDING_REVIEW` for all profiles; candidate safety is `PASS` and RAW mapping is complete |
| Exact duplicate evidence | 16 `Administrativ` fields | Exact across 10,949 municipality rows |
| District shared-field evidence | 71 exact + 3 normalized | `AAB_NAME`, `N2D_NAME`, and `AAV_NAME` identified; exact counts and comparison-only rules are documented |
| District quantitative evidence | 2 fields | Historical population aggregation was exact; Stage 01 numeric preservation is `PASS` with 131 exact district matches and 269 source-value differences; future typed SQL reconciliation and numeric round-trip remain pending |
| Regional membership evidence | 8 fields across two sheets | Stage 03 SSMS validation `PASS`: 448 + 408 rows, zero duplicate coordinates/tuples, explicit no-region codes classified; typed/report guard pending |
| Metadata column accounted | 1 positional column / 14 rows | Retained in RAW/control metadata |

The `250` investigation count means “requires domain-semantic approval before
implementation”; it does not mean that 250 fields are unmapped or unsafe at
the candidate-type level. The source and RAW coverage is complete.

## Duplicate storage and data-loss risks

| Risk | Disposition |
|---|---|
| Repeating the 16 administrative fields in two typed tables | Store one canonical municipality/district value; keep both source occurrences in RAW and validate exact equality |
| Repeating district classifications on every municipality | Store district-grain values once after the pending source-wide equality gate; do not promote if values are not consistent |
| Treating `KRS_NAME` as a key | Use exact text `KRS2025`; names are descriptive/validation values only |
| Casting identifiers to integer | Prohibited; all source identifiers are text and leading zeros are material |
| Filling missing `ReferenceDate` | Prohibited; only the explicit `Nutzungshinweise` date is recorded |
| Flattening regional memberships | Prohibited; use one relationship row per source membership and `RegionType` |
| Narrowing strings before profiling | Prohibited; retain RAW and use conservative candidate widths |
| Aggregating after a one-to-many bridge join | Prohibited; aggregate at the fact grain before joining memberships |

## Pending validation queries

Stage 03 regional-source validation and Stage 04 source-lineage/reference-date
validation are recorded above as `PASS` from the SSMS exports. The queries
below remain required for typed promotion and the other unresolved semantic
gates; each must be read-only:

1. For every source field, count `Data` rows, NULLs, explicit blanks, distinct
   values, maximum Unicode length, and failed numeric parses where numeric typing
   is proposed.
2. Compare `Gemeindereferenz` positions 79–150 to `Kreisreferenz` positions
   5–76 by `KRS2025`; verify the documented `AAB_NAME`, `N2D_NAME`, and
   `AAV_NAME` rules and reject any other mismatch.
3. Compare `Bez_KRS` and every district attribute across all municipalities
   within each `KRS2025`; report any within-district variation rather than
   selecting an arbitrary value.
4. Validate `(SourceFileId, KRS2025)` uniqueness for district rows and
   `(SourceFileId, GEM2025)` uniqueness for municipality rows in the proposed
   typed source slice.
5. Retain the Stage 03 result that repeated rows are distinct memberships,
   source coordinates are unique, and full membership tuples are unique; apply
   the same source-coordinate rule to any future workbook version.
6. Join each candidate typed row back to one and only one
   `(SourceFileId, SourceWorksheetId, SourceRowNumber)` in `raw.BbsrRows` and
   compare `SourceRowSha256`.
7. Run explicit municipality-to-district and district-to-region cardinality
   tests, including a double-counting test for population, area, and any future
   charging measures; filter `MembershipStatus='MEMBER'` for actual region
   counts.

The complete six-stage SSMS read-only validation pack is maintained in
[`../sql/bbsr_validation/README.md`](../sql/bbsr_validation/README.md). It
includes the existing target-identity, source-version, worksheet/row
traceability, 250-position, NULL `ReferenceDate`, composite-key, and
double-counting checks plus the newly explicit `fl25`, all-field, and
`KGN2024`/`99`/`999` gates. None of those typed checks is claimed to have
executed in this documentation-only update. Stage 03 and Stage 04 source
checks are the exceptions and are evidenced by `sql/test/40.csv` through
`sql/test/50.csv` and `sql/test/51.csv` through `sql/test/64.csv`.
Typed checks remain conditional on approved typed-table creation.

Stage status is consistent with the retained evidence: Stage 01 is `PASS` for
strict numeric preservation with 131 exact district matches and 269
source-value differences; Stage 02 technical profiling is `PASS` for 250/250
positions while domain semantics are `PENDING_REVIEW`; and Stages 03 and 04 are
`PASS (SSMS runtime verified)`. Stages 05 and 06 typed-table validation were
not executed at the time of the original draft. The typed model is now
implemented and validated; see the final implementation closeout below.

Final status is superseded by the implementation closeout below.

## Final implementation closeout — 2026-11-27 UTC

The target-gated migration
[`../sql/migrations/20261127_01_create_bbsr_typed_model.sql`](../sql/migrations/20261127_01_create_bbsr_typed_model.sql)
materializes all 250 source positions through explicit source-column INSERT
lists: 75 municipality fields, 76 district fields, and four fields on each of
the two regional worksheets. It committed 10,949 municipality rows, 400
district rows, and 856 regional rows for `SourceFileId=5` and SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.

### Deployed type and NULLability contract

Every source text field is `NVARCHAR` with `Latin1_General_100_BIN2`, retaining
source text exactly. The source identifiers are not numeric. The source-field
position mapping and final widths are:

| Source slice | Final source-text type | NULLability | Notes |
|---|---|---|---|
| Municipality positions 1–75 | Explicit `NVARCHAR(n)` widths from the exact field profile; keys `GEM2025 NVARCHAR(8) NOT NULL`, `GEM2025_RS NVARCHAR(12) NOT NULL`; all remaining source fields nullable | Keys not null; other source fields nullable | `fl25 NVARCHAR(19)`, `bev25 NVARCHAR(7)`, `KRS2025 NVARCHAR(8) NOT NULL` |
| District positions 1–76 | Explicit `NVARCHAR(n)` widths from the exact field profile; `KRS2025 NVARCHAR(8) NOT NULL`; remaining source fields nullable | Key not null; other source fields nullable | `fl25 NVARCHAR(18)`, `bev25 NVARCHAR(7)`, `Bez_KRS NVARCHAR(16)` |
| Metropolregionen positions 1–4 | `KRS2025 NVARCHAR(8) NOT NULL`, `KRS_NAME NVARCHAR(44) NOT NULL`, `RegionCode NVARCHAR(3) NOT NULL`, `RegionName NVARCHAR(56) NOT NULL` | All four not null | `RegionType='Metropolregion'`, `RegionSourceField='KMR2025'` |
| Grenzregionen positions 1–4 | `KRS2025 NVARCHAR(8) NOT NULL`, `KRS_NAME NVARCHAR(44) NOT NULL`, `RegionCode NVARCHAR(3) NOT NULL`, `RegionName NVARCHAR(56) NOT NULL` | All four not null | `RegionType='Grenzregion'`, `RegionSourceField='KGN2024'` |

The complete field-by-field width and nullability definition is executable in
the migration itself; there are no catch-all `NVARCHAR(512)` or `NVARCHAR(2000)`
columns in the committed tables. Lineage columns are `SourceFileId BIGINT NOT
NULL`, `SourceWorksheetId BIGINT NOT NULL`, `SourceIdentifier NVARCHAR(512)
NOT NULL`, `SourceRowNumber INT NOT NULL`, `SourceRowKind VARCHAR(20) NOT
NULL`, `SourceColumnCount SMALLINT NOT NULL`, `SourceColumnPresenceMask
VARBINARY(19) NOT NULL`, `SourceRowSha256 VARBINARY(32) NOT NULL`,
`ReferenceYear SMALLINT NOT NULL`, and nullable `ReferenceDate DATE`.
Numeric sidecars are `Population2025 BIGINT NULL` and
`AreaKm2_2025 DECIMAL(21,17) NULL`; the original numeric text remains beside
them.

Stage 05 and Stage 06 runtime reports are
[`../reports/bbsr-stage05-runtime.txt`](../reports/bbsr-stage05-runtime.txt)
and [`../reports/bbsr-stage06-runtime.txt`](../reports/bbsr-stage06-runtime.txt).
They report `FailureCount=0 PASS`, 157 exact text fields with zero mismatches,
zero numeric failures, and the documented 131/269 district area result.

## Hardened post-deployment acceptance validation — 2026-11-27 UTC — v2026-11-27.1

The superseding read-only runtime evidence is retained in
[`../reports/bbsr-stage05-runtime-20261127-hardened.txt`](../reports/bbsr-stage05-runtime-20261127-hardened.txt)
and
[`../reports/bbsr-stage06-runtime-20261127-hardened.txt`](../reports/bbsr-stage06-runtime-20261127-hardened.txt).
The separate Stage 05/06 checks ran after the already-committed migration;
the migration was not rerun or altered.

Stage 05 finished `PASS` with `FailureCount=0`: exact 10,949/400/856 row
counts, natural/source-coordinate uniqueness, blank-key checks, municipality
regional-key uniqueness, source version and worksheet checks, deployed typed
foreign keys, parent existence, and all four region cardinalities passed.

Stage 06 finished with `FailureCount=0` and status
`PASS_WITH_LINEAGE_LIMITATION`. All 157 materialized text columns (76
municipality, 76 district, four membership, plus `Bez_KRS`) were checked with
NULL equivalence, exact `DATALENGTH`, and complete `VARBINARY(MAX)` equality;
there were zero mismatches. The mapping audit covered all 250 original
worksheet-local positions, with 161 mapped source occurrences and 89
remaining RAW-only occurrences. No `LEN`-based byte check was used.

The independent aggregation check used RAW district totals
(400; population `83467117`; area `357675.51000000000046700`), distinct
eligible districts (301; population `67584608`; area
`256888.72000000000051400`), a separate `EXISTS` safe-filter path with the
same eligible totals, and a naive 391-row membership join. Exact naive-join
overcounts were population `24934121` and area
`66209.28000000000019600`. District reconciliation remained 131 exact area
matches and 269 genuine source-area differences.

The typed tables have no canonical `(SourceFileId, SourceWorksheetId,
SourceRowNumber)` foreign key to `raw.BbsrRows`; the district table's existing
RAW FK is for the separate `Bez_KRS` provenance coordinate. This is reported
as three provenance limitations, not hidden as a PASS. Typed-to-RAW live
lineage comparisons, including `ReferenceDate` and the full `Bez_KRS`
coordinate, passed. RAW/ctl unchanged is inferred from the read-only
operation and validator contents, not independently proven by before/after
snapshots. Excel-to-RAW fidelity was not independently proven because the
original workbook was not rechecked.

## Stage 07 independent Excel-to-RAW integrity audit - 2026-11-27 UTC

The independent read-only audit is recorded in
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.json)
with a human-readable summary in
[`../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md`](../reports/bbsr-stage07-excel-to-raw-integrity-audit-20261127.md).
Stage 07 is `PASS` for the present-day Excel-to-RAW comparison. It verified the
exact physical workbook
`C:\PowerBI\EVChargingRaw\bbsr\raumgliederungen-referenzen-2025.xlsx`,
size `8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`, against
`ctl.SourceFileId = 5`.

All six worksheets were independently examined in original order. The audit
compared `23,178` retained rows and `1,851,872` worksheet-local positions,
plus `3,476,700` SQL RAW storage positions including NULL checks for columns
outside each worksheet width. The source contained `1,830,006` populated
cells. Reader-to-RAW exact text/UTF-16 comparisons had `0` mismatches;
OOXML-to-reader logical mismatches, lexical differences, Unicode differences,
whitespace differences, blank/presence discrepancies, and unexplained or
lossy conversions were all `0`.

The independent OOXML type breakdown was `1,110,783` shared-string cells and
`719,227` default numeric cells, of which four were style-only missing cells;
there were no formulas. All `719,223` stored numeric lexemes survived exactly
through the reader and RAW comparison, with no numeric representation review
required. Independent row-hash reconstruction matched the existing reader and
RAW hash for all `23,178` rows. Independently rebuilt presence masks matched
all `23,178` RAW masks. Source metadata preserved the territorial evidence
`Gebietsstand 31.12.2025` and the separate workbook-status text
`Stand 11.09.2026`.

This result is a comparison of the workbook and database state observed during
this run; it does not prove historical RAW/ctl immutability. The three
previously reported missing canonical RAW-coordinate foreign keys in the typed
tables remain a separate unresolved limitation.

## Stage 08 - RAW coordinate foreign-key readiness audit - 2026-11-27 UTC

The new read-only runtime evidence is retained in
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.json)
and
[`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.md`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-runtime.md).
The audit executed against `GermanyEVCharging`, `SourceFileId = 5`, and did
not run a migration/import or issue DDL/DML.

The actual RAW parent key is the trusted, enabled unique constraint
`UQ_raw_BbsrRows_SourceCoordinate` on
`raw.BbsrRows(SourceFileId, SourceWorksheetId, SourceRowNumber)`. The separate
RAW primary key is `PK_raw_BbsrRows(BbsrRowId)`. All three typed coordinate
columns match the RAW SQL Server definitions (`BIGINT`, `BIGINT`, `INT`), are
`NOT NULL`, and have matching clustered source-coordinate primary-key indexes.

| Typed table | Typed rows | Exact RAW matches | Missing | Duplicate groups | Invalid coordinates | Referenced RAW rows not `Data` | Recommendation |
|---|---:|---:|---:|---:|---:|---:|---|
| `dbo.BbsrMunicipality` | 10,949 | 10,949 | 0 | 0 | 0 | 0 | `READY` |
| `dbo.BbsrDistrict` | 400 | 400 | 0 | 0 | 0 | 0 | `READY` |
| `dbo.BbsrDistrictRegionMembership` | 856 | 856 | 0 | 0 | 0 | 0 | `READY` |

The existing FK inventory contained 12 trusted and enabled relationships.
`FK_BbsrDistrict_BezKrsRawCoordinate` is a separate provenance relationship:
it maps `SourceFileId, BezKrsSourceWorksheetId, BezKrsSourceRowNumber` to RAW,
not the district's canonical `SourceFileId, SourceWorksheetId,
SourceRowNumber`. Its 400 provenance rows had zero missing/non-Data rows,
identifier mismatches, or row-hash mismatches, and none shared the district's
canonical coordinate.

The overall audit state is `READY_FOR_CONSTRAINT_REVIEW`, not Stage 08
`PASS`; all three proposed FKs remain `NOT_IMPLEMENTED`. A trusted
`WITH CHECK` creation would validate existing rows and may acquire schema/data
locks. The database observed `READ_COMMITTED` with both snapshot options off.
The existing/import relationship behavior is `NO_ACTION`, so RAW source
version retirement must remove typed dependents before referenced RAW rows;
the `SourceFileId` component otherwise scopes future versions. These lifecycle
and maintenance-window conditions require explicit review before any DDL.

## Stage 09 final evidence reconciliation - 2026-11-27 UTC

Stage 09 is `COMPLETE`. This is a read-only documentation and evidence
closeout; it does not authorize or execute a migration, import, DDL, or DML.

Evidence checked:

- [`../reports/bbsr-stage07-local-20261127-130601.json`](../reports/bbsr-stage07-local-20261127-130601.json)
- [`../reports/bbsr-stage07-local-20261127-130601.md`](../reports/bbsr-stage07-local-20261127-130601.md)
- [`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.json)
- [`../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md`](../reports/bbsr-stage08-raw-coordinate-fk-readiness-20261127-local.md)
- [`../reports/bbsr-stage09-validation-20261127T125024Z.json`](../reports/bbsr-stage09-validation-20261127T125024Z.json)
- [`../reports/bbsr-stage09-validation-20261127T125024Z.md`](../reports/bbsr-stage09-validation-20261127T125024Z.md)
- [`../reports/bbsr-stage09-validation-20261127.json`](../reports/bbsr-stage09-validation-20261127.json)
- [`../reports/bbsr-stage09-validation-20261127.md`](../reports/bbsr-stage09-validation-20261127.md) (cross-checked because the Stage 07/08 evidence embeds that path)

Stage 07 executed with exit code `0` and overall status `PASS`. Its mandatory
failure list is empty and all 21 mandatory statuses pass. The approved source
identity is `SourceFileId = 5`, `raumgliederungen-referenzen-2025.xlsx`,
`8768335` bytes, SHA-256
`083f7740c3cf2d858c79482e63ca6c7e4680248c5bd6e207ebc9df6ede953525`.
Independent checks confirmed `23178` retained rows, `3476700` RAW physical
positions, `0` reader-to-RAW text mismatches, `0` row-metadata mismatches,
`0` presence-mask mismatches, `0` row-hash mismatches, and no missing, extra,
or duplicate RAW coordinates.

Stage 08 executed with exit code `0` and status `EXECUTED`; its overall status
is `READY_FOR_CONSTRAINT_REVIEW`. All nine named mandatory gates pass,
`all_mandatory_gates_passed` is true, and the mandatory-failure list is empty.
Exact canonical-coordinate matches are `10949/10949` for
`BbsrMunicipality`, `400/400` for `BbsrDistrict`, and `856/856` for
`BbsrDistrictRegionMembership`; missing, duplicate, invalid, and non-Data
anomalies are zero. The proposed parent is the unique
`UQ_raw_BbsrRows_SourceCoordinate` key.

Stage 09 test evidence is `PASS`: 24 negative tests, 155 regression tests,
and 179 full-suite tests, all with zero failures, errors, or skips. The report
marks the run read-only with `database_modified = false` and
`workbook_modified = false`.

The three canonical RAW-coordinate foreign keys remain `NOT IMPLEMENTED`.
Stage 08 readiness is a constraint-review recommendation, not deployment.
Historical RAW/ctl immutability remains unproven because these present-day
read-only checks did not provide before/after historical snapshots. Earlier
reports and their original timestamps are preserved.

## Stage 10 implementation and live-verification handoff - 2026-12-01 UTC

The approved live SQL result supplied for this stage confirms that the three
canonical RAW-coordinate foreign keys now exist and are `ENABLED_TRUSTED`:

| Parent table | Constraint | Parent/reference coordinate |
|---|---|---|
| `dbo.BbsrMunicipality` | `FK_BbsrMunicipality_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |
| `dbo.BbsrDistrict` | `FK_BbsrDistrict_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |
| `dbo.BbsrDistrictRegionMembership` | `FK_BbsrDistrictRegionMembership_RawCoordinate` | `SourceFileId, SourceWorksheetId, SourceRowNumber` -> the same columns on `raw.BbsrRows` |

The migration was not rerun by this workspace. The Stage 10 SQL verifier is
read-only and checks the exact names, parent/reference tables, all three
mapping ordinals, enabled/trusted state, `NOT FOR REPLICATION = false`, and
`NO ACTION` delete/update behavior through `sys.foreign_keys` and
`sys.foreign_key_columns`. It also emits orphan and duplicate audits.

The preserved pre-deployment Stage 08/09 counts were RAW retained `23,178`,
RAW `Data` `23,154`, municipality `10,949`, district `400`, and membership
`856`, with zero missing references and zero duplicate coordinate groups.
Because Stage 10 is DDL-only, the expected post-deployment counts are the
same; the approved-user read-only run must independently record those after
counts before this stage can be marked complete.

The runner correction is recorded in
[`../tools/run_bbsr_stage10_migration.ps1`](../tools/run_bbsr_stage10_migration.ps1):
report-directory initialization no longer evaluates `$PSScriptRoot` in the
parameter default, and native commands use Windows PowerShell-compatible
`System.Diagnostics.Process` capture with separate stdout/stderr and the
actual process exit code. Informational `sqlcmd` stderr therefore does not
become a false failure, while nonzero exits remain failures and full
diagnostics are retained. The read-only handoff is
[`../tools/run_bbsr_stage10_verification.ps1`](../tools/run_bbsr_stage10_verification.ps1).

Offline runner regression tests passed with exit code `0` (`3` tests); the
complete Python suite passed with exit code `0` (`183` tests). Historical
Stage 09 evidence remains preserved: `179` tests, exit code `0`. The sandbox
verification attempt correctly stopped at the identity gate with exit code
`12`; it did not connect to SQL Server. An approved local run must use:

```powershell
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\tools\run_bbsr_stage10_verification.ps1
```

It will create timestamped JSON and text evidence under `reports\`.
The sandbox-only identity-gate evidence is preserved at
[`../reports/bbsr-stage10-verification-20261201T123927Z.json`](../reports/bbsr-stage10-verification-20261201T123927Z.json)
and
[`../reports/bbsr-stage10-verification-20261201T123927Z.txt`](../reports/bbsr-stage10-verification-20261201T123927Z.txt).
Until that run succeeds, the remaining limitations are unchanged: historical
RAW/ctl immutability is not proven by a present-day read-only check, and
unrelated semantic mapping questions remain unresolved. The Stage 10 final
At the time of this handoff entry, the Stage 10 final status was pending the
approved-user evidence; the final result is recorded below.

### Stage 10 final read-only verification - 2026-12-01 13:24:42 UTC

The corrected verifier was executed under `ws2025\saeed` against local
`ws2025\SQLEXPRESS` over Shared Memory. It returned SQLCMD exit code `0`,
reported `Status = PASS`, and the runner reported
`BBSR_TECHNICAL_SEPARATION_COMPLETE`. The worksheet catalog passed with
explicit `Latin1_General_100_BIN2` comparisons on both sides of each textual
set comparison; no `-W` or `-h` option is combined with the preserved `-y 0`
and `-Y 0` options.

The live evidence records RAW retained `23,178`, RAW `Data` `23,154`,
municipality `10,949`, district `400`, and membership `856`. The approved
source SHA-256 matched as `varbinary(32)` for `SourceFileId = 5`; the report's
uppercase hexadecimal display is only formatting. All three canonical
coordinate FKs are enabled and trusted with the exact three-column mappings,
zero orphan coordinates, and zero duplicate coordinate groups. The runner
records `read_only = true`, `database_modified = false`, and
`migration_executed = false`.

Final evidence: [`bbsr-stage10-verification-20261201T132442Z.json`](../reports/bbsr-stage10-verification-20261201T132442Z.json)
and [`bbsr-stage10-verification-20261201T132442Z.txt`](../reports/bbsr-stage10-verification-20261201T132442Z.txt).
The earlier blocked, failed, and pre-deployment reports remain preserved. The
complete automated suite passed with `186` tests and one safety skip; the
focused Stage 10 module passed with `6` tests and one safety skip.
