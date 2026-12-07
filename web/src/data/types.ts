export interface NationalCharging {
  geographyName: string
  bnetzaReferenceDate: string
  equipmentCount: number
  declaredChargingPointCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
  pointsGe150Kw: number
  pointsGe350Kw: number
  equipmentNominalPowerMw: number
  fastPointSharePct: number
  pointsGe150SharePct: number
  pointsGe350SharePct: number
}

export interface PowerBand {
  order: number
  name: string
  bnetzaReferenceDate: string
  chargingPointCount: number
  chargingPointSharePct: number
}

export interface EquipmentStatus {
  order: number
  name: string
  bnetzaReferenceDate: string
  equipmentCount: number
  equipmentSharePct: number
}

export interface UrbanRuralPowerBand {
  name: string
  chargingPointCount: number
  chargingPointSharePct: number
}

export interface UrbanRuralType {
  typeCode: number
  shortLabel: string
  categoryName: string
  sourceCategoryNameDe: string
  bbsrReferenceDate: string
  bnetzaReferenceDate: string
  historicalUnitCount: number
  sourceComponentCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
  pointsGe150Kw: number
  pointsGe350Kw: number
  chargingPointNationalSharePct: number
  fastPointSharePct: number
  pointsGe150SharePct: number
  pointsGe350SharePct: number
  powerBands: UrbanRuralPowerBand[]
}

export interface NationalHistoryRow {
  stockDate: string
  sourceReportSnapshot: string
  bevStock: number
  phevStock: number
  passengerCarStock: number
  combinedPluginStock: number
  bevPenetrationPct: number
  phevPenetrationPct: number
}

export interface StateCharging {
  stateName: string
  bnetzaReferenceDate: string
  equipmentCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
  pointsGe150Kw: number
  pointsGe350Kw: number
  equipmentNominalPowerMw: number
  fastPointSharePct: number
  pointsGe150SharePct: number
  pointsGe350SharePct: number
  chargingPointNationalSharePct: number
}

export interface StateComparison {
  stateName: string
  kbaReferenceDate: string
  bnetzaReferenceDate: string
  passengerCarStock: number
  bevPassengerCarStock: number
  phevPassengerCarStock: number
  bevPenetrationPct: number
  chargingPointCount: number
  fastPointCount: number
  fastPointSharePct: number
  pointsGe150Kw: number
  pointsGe350Kw: number
  comparisonScope: string
  crossSourceTemporalLabel: string
  crossSourceDateNote: string
}

export interface EvAdoptionRow {
  stateName: string
  kbaReferenceDate: string
  passengerCarStock: number
  bevStock: number
  phevStock: number
  combinedPluginStock: number
  bevPenetrationPct: number
  phevPenetrationPct: number
  combinedPluginPenetrationPct: number
  bevStockChangeFromPrevious: number | null
  bevGrowthPctFromPrevious: number | null
  phevStockChangeFromPrevious: number | null
  phevGrowthPctFromPrevious: number | null
  bevPenetrationChangePpFromPrevious: number | null
  bevContributionToSixteenStateChangePct: number | null
  bevStockChangeFromJanuary: number | null
  bevGrowthPctFromJanuary: number | null
  phevStockChangeFromJanuary: number | null
  phevGrowthPctFromJanuary: number | null
  bevPenetrationChangePpFromJanuary: number | null
  bevContributionToSixteenStateChangePctFromJanuary: number | null
}

export interface DistrictCharging {
  districtCode: string
  districtName: string
  stateName: string
  bbsrReferenceDate: string
  bnetzaReferenceDate: string
  sourceComponentCount: number
  boundaryCompatibilityStatus: string
  equipmentCount: number
  declaredChargingPointCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
  pointsGe150Kw: number
  pointsGe350Kw: number
  unclassifiablePowerPointCount: number
  equipmentNominalPowerMw: number
  fastPointSharePct: number
  pointsGe150SharePct: number
  pointsGe350SharePct: number
}

export interface OperatorCharging {
  operatorLabel: string
  operatorPrivacyStatus: 'PUBLISHED_LABEL' | 'WITHHELD_INDIVIDUAL_LABELS'
  bnetzaReferenceDate: string
  stateName: string
  equipmentCount: number
  chargingPointCount: number
  normalChargingPointCount: number
  fastChargingPointCount: number
}

export interface DashboardQuality {
  sourcePopulatedBnetzaRows: number
  normalizedEquipmentRows: number
  equipmentPointMismatches: number
  orphanPointRows: number
  duplicateEquipmentKeys: number
  duplicatePointKeys: number
  pointsWithoutValidPower: number
  crosswalkSourceGeographies: number
  crosswalkMappedSourceGeographies: number
  kbaDistrictCodes: number
  provisionalCrosswalkMappings: number
  kbaDistrictDateRows: number
  duplicateKbaDistrictDateKeys: number
  coordinateExceptions: number
  sharedTrierKbaCode: string
  sharedTrierJulyBevStock: number
  publicKeyExposure: string
}

export interface DashboardMeta {
  exportVersion: string
  preparationVersion: string
  sourceFiles: Array<{ filename: string; sha256: string; role: string }>
  sourceDates: { bnetza: string; kba: string }
  quality: DashboardQuality
  validation: {
    equipmentCount: number
    chargingPointCount: number
    normalChargingPointCount: number
    fastChargingPointCount: number
    pointsGe150Kw: number
    pointsGe350Kw: number
    equipmentNominalPowerMw: number
    nationalBevStock: number
    nationalPhevStock: number
    sixteenStateBevStock: number
    historicalKbaObservations: number
    regionalAdoptionRows: number
    regionalAdoptionStates: number
    regionalAdoptionDates: number
    federalStates: number
    powerBandsMutuallyExclusive: boolean
    historicalBbsrUnits: number
    bbsrSourceComponents: number
    urbanRuralChargingPointCount: number
    operatorExportRows: number
    operatorBuckets: number
    withheldOperatorEquipmentCount: number
    withheldOperatorChargingPointCount: number
  }
  map: {
    featureCount: number
    source: string
    license: string
    sourceUrl: string
    assetUrl: string
  }
}

export interface DashboardData {
  meta: DashboardMeta
  national: NationalCharging
  powerBands: PowerBand[]
  urbanRural: UrbanRuralType[]
  equipmentStatus: EquipmentStatus[]
  history: NationalHistoryRow[]
  stateCharging: StateCharging[]
  stateComparison: StateComparison[]
  evAdoption: EvAdoptionRow[]
  districts: DistrictCharging[]
  operators: OperatorCharging[]
}

export interface GeoFeature {
  type: 'Feature'
  id?: string | number
  properties: { id?: string; name: string; type?: string }
  geometry: unknown
}

export interface GeoJsonFeatureCollection {
  type: 'FeatureCollection'
  features: GeoFeature[]
}
