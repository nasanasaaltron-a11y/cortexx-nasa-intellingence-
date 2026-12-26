# Data sources and capability admission

Catalog version 0.1.0; official documentation review date 2026-12-26. The canonical machine-readable registry is [sources.json](../catalog/sources.json). It contains 19 candidate sources and exactly 20 capabilities. No source has been fetched as a scientific payload, ingested, or scientifically validated for this project. No source is enabled merely because its page is readable.

## Twenty capabilities, one evidence system

| Capability | Phase | Candidate source IDs | Boundary |
| --- | --- | --- | --- |
| Regional weather and heat | MVP | power, nws | Historical temperature/humidity context; no medical heat-risk or impact prediction |
| Climate variability | roadmap | gistemp, cdo | Defined baseline anomalies; distinguish climate from short weather windows |
| Precipitation | MVP | power, imerg | POWER daily context first; IMERG only after independent product admission |
| River hydrology | MVP | usgs_water | Observed discharge/stage history; no flood forecasting |
| Water quality | roadmap | usgs_quality | Reported analytes and sampling context; no potability determination |
| Soil moisture | roadmap | smap | Masked retrievals and documented depth |
| Vegetation and agriculture context | roadmap | sentinel2 | Reflectance/NDVI history; no unvalidated crop yield or species inference |
| Land cover change | roadmap | sentinel2 | Validated classes/area change with uncertainty |
| Thermal fire observations | roadmap | firms | Past detections only; no spread/impact prediction |
| Atmospheric composition | roadmap | s5p | Column products; no individual exposure estimate |
| Ocean color | roadmap | ocean | Blocked until documentation and product contract verified |
| Cryosphere | roadmap | seaice | Extent/concentration context with correct units |
| Terrain and surface elevation | roadmap | cop_dem | Actual DSM-backed 3D only after datum/license/QA gates |
| Seismic history | roadmap | quakes | Historical catalogue explanation; no hazard or impact prediction |
| Solar resource context | MVP | power | Optional passive daily irradiance context; no plant output guarantee |
| Observed space weather | roadmap | swpc | Observed solar wind only; no propagation/impact predictions |
| Magnetosphere and plasma | roadmap | cdaweb | Historical public instrument data with coordinate frames |
| Planetary science | roadmap | pds | Archived measurements; no navigation or targeting |
| Astronomical observations | roadmap | heasarc | Released archival data and documented calibration |
| Space Life Science equipment telemetry | roadmap | None approved | Only benign equipment temperature/power/uptime; blocked: no specific licensed public feed identified |

MVP means planned for the first bounded prototype, not implemented. An MVP capability may name a later source: precipitation begins with POWER while IMERG admission is later. Optional solar-resource context shares POWER; it does not expand the first release into a separate product. Water quality is distinct from river discharge and is outside the initial prototype.

## Source inventory and evidence

### NASA POWER daily (`power`)

[Official documentation](https://power.larc.nasa.gov/docs/services/api/temporal/daily/) · Publisher: NASA · Review: **documentation_reviewed**.

- Definitions/units: T2M: air temperature at 2 m [degC]; RH2M: relative humidity at 2 m [%]; PRECTOTCORR: corrected precipitation rate [mm/day]; ALLSKY_SFC_SW_DWN: downward shortwave energy [kWh/m2/day for selected community; confirm metadata].
- Coverage: Global gridded; parameter-specific periods; daily API documents availability from 1981, but do not assume each variable spans it.
- Cadence/latency: Daily aggregation; near-real-time end varies by parameter; observed publication lag not measured.
- Access/auth: Public API; no key in documented example; respect request and parameter limits.
- Rights: NASA product citation/acknowledgment and upstream restrictions must be recorded; no blanket license inferred.
- Quality/missingness: Fill values, native grid support, modeled/reanalysis inputs, time standard and daily completeness; not local station truth.
- Version: API response version and upstream product versions unpinned; record response metadata.

### NWS observations (`nws`)

[Official documentation](https://www.weather.gov/documentation/services-web-api) · Publisher: NOAA · Review: **documentation_reviewed**.

- Definitions/units: Station temperature [unitCode in payload], wind speed [payload unit], relative humidity [%]; normalize only from metadata.
- Coverage: US NWS service areas; station-specific history.
- Cadence/latency: Station reporting and publication vary; latest is not guaranteed current.
- Access/auth: Descriptive User-Agent; no paid API; rate limits apply.
- Rights: API documentation states open data free for any purpose; retain agency attribution.
- Quality/missingness: Nulls, station outages, QC flags, observation timestamp and station distance; exclude forecast routes in initial scope.
- Version: API schema/product versions captured per response.

### Climate Data Online (`cdo`)

[Official documentation](https://www.ncei.noaa.gov/cdo-web/webservices/v2) · Publisher: NOAA NCEI · Review: **documentation_reviewed**.

- Definitions/units: Daily maximum/minimum air temperature and precipitation; units/scales depend on dataset and selected units.
- Coverage: Global station archive; exact station/date coverage from dataset metadata.
- Cadence/latency: Daily/monthly datasets; publication and revision delay vary.
- Access/auth: Token required; documented request quotas; no token acquired.
- Rights: Review dataset use constraints and citation; government hosting alone is not a license determination.
- Quality/missingness: Station changes, flags, gaps, accumulation periods and unit scaling must be decoded.
- Version: CDO API v2; select and pin dataset/version separately.

### USGS Water Data OGC API (`usgs_water`)

[Official documentation](https://api.waterdata.usgs.gov/docs/ogcapi/) · Publisher: USGS · Review: **documentation_reviewed**.

- Definitions/units: Discharge [source unit e.g. ft3/s; normalize m3/s]; gage height [ft or m, local datum].
- Coverage: US monitoring locations; start/end differ by station and parameter.
- Cadence/latency: Continuous measurements and daily values; sensor and reporting intervals differ; provisional records can change.
- Access/auth: Public queries; API key provides higher limits per docs; no key acquired.
- Rights: Record USGS attribution and collection use constraints before redistribution.
- Quality/missingness: Provisional/approved flags, ice/maintenance, censoring, datum changes; gage height is not absolute elevation.
- Version: OGC API v1; preserve collection/schema and record revision.

### USGS water quality samples (`usgs_quality`)

[Official documentation](https://api.waterdata.usgs.gov/docs/) · Publisher: USGS · Review: **documentation_reviewed**.

- Definitions/units: Water temperature [degC], dissolved oxygen [mg/L], analyte concentration [reported unit]; analyte/method/fraction required.
- Coverage: Sample sites and campaigns; no continuous universal coverage.
- Cadence/latency: Irregular sample collection and laboratory release; latency unmeasured.
- Access/auth: Official Samples API discovery; exact routes and current auth to validate.
- Rights: Review collection rights and attribution including partner records.
- Quality/missingness: Detection limits, censored results, sample medium, methods and contamination flags; no drinking-safety claim.
- Version: Select schema, method code and result revision before adapter enablement.

### Copernicus Sentinel-2 (`sentinel2`)

[Official documentation](https://dataspace.copernicus.eu/data-collections/copernicus-sentinel-missions/sentinel-2) · Publisher: ESA / European Commission / CDSE · Review: **documentation_reviewed**.

- Definitions/units: L2A surface reflectance [dimensionless, apply scale/offset]; derived NDVI [(NIR-red)/(NIR+red), dimensionless].
- Coverage: Land/coastal acquisitions; mission history and tile coverage vary; 10/20/60 m bands must not be conflated.
- Cadence/latency: Nominal repeat acquisition does not ensure cloud-free imagery; processing delay to measure.
- Access/auth: CDSE registration/OAuth may be required for downloads; catalogue and service quotas differ.
- Rights: Copernicus Sentinel data terms; retain product attribution; hosted processing quotas are separate.
- Quality/missingness: Cloud/shadow/snow masks, saturation, atmospheric correction, processing baseline changes; no direct crop-yield truth.
- Version: Pin product ID, processing baseline, band definitions and granule revision.

### Copernicus DEM (`cop_dem`)

[Official documentation](https://dataspace.copernicus.eu/explore-data/data-collections/copernicus-contributing-missions/collections-description/COP-DEM) · Publisher: ESA / Copernicus · Review: **documentation_reviewed**.

- Definitions/units: Digital surface elevation [m]; vertical datum and horizontal CRS must be read from product handbook.
- Coverage: GLO-30/GLO-90 global instances; EEA-10 access restricted; gaps filled from other acquisitions.
- Cadence/latency: Mostly static multi-year acquisition; versioned releases, not live terrain.
- Access/auth: Registered access described for GLO-30/90; eligibility differs for EEA-10.
- Rights: Product-specific DEM license and attribution; review before serving tiles.
- Quality/missingness: DSM includes vegetation/buildings; void filling, water flattening, seams, datum and vertical error.
- Version: Pin instance, release, tile ID, source acquisition and handbook revision.

### GPM IMERG (`imerg`)

[Official documentation](https://gpm.nasa.gov/data/imerg) · Publisher: NASA · Review: **documentation_reviewed**.

- Definitions/units: Precipitation rate [mm/h]; accumulated precipitation [mm] requires valid integration intervals.
- Coverage: Broad global satellite-derived coverage; exact latitude/time coverage depends on release.
- Cadence/latency: Subdaily products; Early/Late/Final have different delays; no fixed latency promised here.
- Access/auth: Distribution route may require Earthdata Login; discover exact collection before fetch.
- Rights: GPM data policy and collection DOI/citation to record.
- Quality/missingness: Retrieval uncertainty, snow/orography/coasts, gauge adjustment; never splice runs without labels.
- Version: Select exact collection/version and run class; not pinned.

### SMAP soil moisture (`smap`)

[Official documentation](https://smap.jpl.nasa.gov/data/) · Publisher: NASA JPL / NSIDC · Review: **documentation_reviewed**.

- Definitions/units: Volumetric surface soil moisture [m3/m3]; freeze/thaw [categorical]; depth/product definition required.
- Coverage: Global land with masks; EASE-Grid and posting depend on product.
- Cadence/latency: L2 half-orbit; L3 daily composites; L4 modeled products have different time support.
- Access/auth: NASA DAAC access; Earthdata Login may be required.
- Rights: Collection terms and DOI/citation required.
- Quality/missingness: Frozen ground, vegetation, RFI, open water; distinguish retrieval from assimilated model estimates.
- Version: Pin collection, release, grid and retrieval flags; not pinned.

### FIRMS active fire detections (`firms`)

[Official documentation](https://firms.modaps.eosdis.nasa.gov/api/) · Publisher: NASA LANCE · Review: **documentation_reviewed**.

- Definitions/units: Thermal hotspot detection [event]; fire radiative power [MW where provided].
- Coverage: Sensor-dependent satellite swaths; NRT and standard products differ.
- Cadence/latency: Overpass and NRT publication vary; archive completeness must be checked.
- Access/auth: MAP_KEY required for relevant API routes; quota and route availability apply.
- Rights: Record sensor/product citation and FIRMS use terms.
- Quality/missingness: Clouds, missed overpasses, false positives, confidence flags; hotspot is not burned area or predicted spread.
- Version: API page reports 4.3.2 at review; pin sensor and processing product independently.

### Sentinel-5P atmospheric composition (`s5p`)

[Official documentation](https://dataspace.copernicus.eu/data-collections/copernicus-sentinel-missions/sentinel-5p) · Publisher: ESA / Copernicus · Review: **documentation_reviewed**.

- Definitions/units: NO2 column [mol/m2 in selected L2 product; confirm]; ozone/other species use product-specific column units.
- Coverage: Global orbital swaths; L2 availability described from April 2018.
- Cadence/latency: Daily global observation goal; cloud/QA filtering limits usable samples; run-specific latency.
- Access/auth: CDSE product discovery and download authentication/quotas to validate.
- Rights: Copernicus product terms and processor citation required.
- Quality/missingness: Column abundance is not ground-level exposure; clouds, QA thresholds, averaging kernels and bias.
- Version: Pin processor, run type, species, QA threshold and product baseline.

### NASA Ocean Color (`ocean`)

[Official documentation](https://oceancolor.gsfc.nasa.gov/) · Publisher: NASA OB.DAAC · Review: **documentation_unavailable**.

- Definitions/units: Candidate chlorophyll-a [mg/m3] and remote-sensing reflectance [sr-1]; exact product contracts unverified.
- Coverage: Candidate global ocean products; selected sensor and release unresolved.
- Cadence/latency: Product-dependent orbit/composite intervals; latency unknown.
- Access/auth: Access and authentication not verified in this review.
- Rights: License/citation review pending; do not redistribute or train yet.
- Quality/missingness: Cloud, glint, atmospheric correction, coastal optical complexity; specifications pending.
- Version: Unselected; do not enable adapter.

### Sea Ice Index (`seaice`)

[Official documentation](https://nsidc.org/data/seaice_index) · Publisher: NSIDC / NOAA · Review: **documentation_reviewed**.

- Definitions/units: Sea ice extent [km2, source files may scale to million km2]; concentration [%].
- Coverage: Arctic/Antarctic hemispheric series; viewer describes records since 1979.
- Cadence/latency: Daily/monthly products; publication lag and revisions require file metadata.
- Access/auth: Public viewer/files; exact distribution route to pin.
- Rights: NSIDC dataset terms, citation and version DOI required.
- Quality/missingness: Pole hole, land/coastal contamination, sensor transitions; extent differs from area.
- Version: Select source dataset version, not just viewer; page notes Basic service level.

### Observed solar wind (`swpc`)

[Official documentation](https://www.spaceweather.gov/products/solar-wind) · Publisher: NOAA SWPC · Review: **documentation_reviewed**.

- Definitions/units: Magnetic field [nT], plasma speed [km/s], density [particles/cm3]; coordinate frame required.
- Coverage: Spacecraft sampling near upstream locations; not a terrestrial spatial grid.
- Cadence/latency: Operational streams; interruptions and spacecraft substitution possible; measure age.
- Access/auth: Public product service; exact observed-only JSON route/schema to pin.
- Rights: NOAA use/citation conditions and upstream spacecraft attribution to retain.
- Quality/missingness: Operational quality; outages, source switching, flags not universally exposed; no propagation or impact model.
- Version: Pin spacecraft, field frame and product schema per retrieval.

### CDAWeb heliophysics (`cdaweb`)

[Official documentation](https://cdaweb.gsfc.nasa.gov/) · Publisher: NASA SPDF · Review: **documentation_reviewed**.

- Definitions/units: Magnetic/electric fields and plasma variables with CDF metadata units; frame and instrument essential.
- Coverage: Selected public mission datasets; inventory determines exact coverage.
- Cadence/latency: Mission-dependent updates and reprocessing; only latest versions may be preserved upstream.
- Access/auth: Public archive and documented access methods; bounded subsets.
- Rights: Dataset PI/mission acknowledgment, DOI and terms must be retained.
- Quality/missingness: CDF fill flags, calibration, coordinate frames, gaps; retain bytes as upstream versions change.
- Version: Pin dataset ID, CDF version, instrument and checksum.

### Planetary Data System (`pds`)

[Official documentation](https://pds.nasa.gov/) · Publisher: NASA · Review: **documentation_reviewed**.

- Definitions/units: Product-specific radiance/reflectance/elevation units; planetary body, reference frame and datum required.
- Coverage: Planetary mission archives; no universal time/spatial coverage.
- Cadence/latency: Mission release schedule; historical products, not live spacecraft control.
- Access/auth: Public archive; select node/product; no paid service required for public access.
- Rights: Product labels, authorship/citations and image-specific rights reviewed per collection.
- Quality/missingness: Calibration, missing lines, geometry, processing level; Earth CRS invalid for planetary coordinates.
- Version: Pin PDS logical identifier/version identifier and label checksum.

### HEASARC astronomy archive (`heasarc`)

[Official documentation](https://heasarc.gsfc.nasa.gov/docs/archive.html) · Publisher: NASA GSFC · Review: **documentation_reviewed**.

- Definitions/units: Event counts [count], count rate [count/s], calibrated flux [product-specific]; instrument response required.
- Coverage: Public mission pointings/catalogues; proprietary periods and coverage vary.
- Cadence/latency: Archive releases and reprocessing, no universal streaming cadence.
- Access/auth: Public archive/catalog APIs; restrict to released products.
- Rights: Mission acknowledgment, paper/data citations and release terms to review.
- Quality/missingness: Good-time intervals, exposure, detector/background response, sky frame; not calibrated by an LLM.
- Version: Pin observation ID, calibration database revision, FITS headers and product version.

### GISTEMP v4 (`gistemp`)

[Official documentation](https://data.giss.nasa.gov/gistemp/) · Publisher: NASA GISS · Review: **documentation_reviewed**.

- Definitions/units: Surface temperature anomaly [degC relative to defined baseline]; not absolute local temperature.
- Coverage: Global/zonal products; file-specific date range and baseline.
- Cadence/latency: Monthly update around the 10th per documentation; past months can be revised.
- Access/auth: Public downloadable files.
- Rights: GISTEMP citation and upstream data references required.
- Quality/missingness: Spatial sampling, baseline and uncertainty; revisions require new asset version.
- Version: v4 analysis; capture file retrieval date and checksum for each revision.

### USGS earthquake catalogue (`quakes`)

[Official documentation](https://earthquake.usgs.gov/fdsnws/event/1/) · Publisher: USGS · Review: **documentation_reviewed**.

- Definitions/units: Magnitude [dimensionless with magnitude type]; depth [km]; occurrence time [UTC].
- Coverage: Global catalogue with detection/completeness varying by network/time.
- Cadence/latency: Event-driven publication and revisions; historical query for initial use.
- Access/auth: Public FDSN API; bounded queries; feeds recommended for real-time display.
- Rights: Retain USGS and contributing-network attribution and catalogue terms.
- Quality/missingness: Uncertainty, automatic/reviewed status, magnitude type and event revisions; no impact prediction.
- Version: FDSN endpoint v1; record event ID and update time.

## Admission states and unresolved facts

`documentation_reviewed` means a readable official page supported the source's existence and general role. It does not certify every proposed variable/unit or a currently working endpoint. `documentation_unavailable` means the review tool could not read the official page; this is not proof the service is down. Ocean Color remains blocked for this reason. A previous USGS blog URL was unavailable; the current official OGC documentation was successfully reviewed instead. No specific Space Life Science equipment feed has been identified, so that capability has no source mapping and remains blocked.

Promote a source through separately recorded gates: product selected → rights reviewed → endpoint tested → sample ingested → scientific QA passed → capability enabled. Each transition needs reviewer, timestamp, evidence artifact, and exact version. The initial catalog intentionally has null product pins and false ingestion/validation flags. These are honest admission blockers, not permission to silently choose a release at runtime.

Variable descriptions are proposed adapter contracts. Confirm every variable name, original unit, scale/offset, time convention, and fill value against the selected product handbook and actual payload. Do not copy a NASA POWER unit from one community/temporal product to another. Explicitly request UTC for the initial POWER adapter and verify the response; the daily API defaults to LST. [POWER daily API](https://power.larc.nasa.gov/docs/services/api/temporal/daily/).

## Provenance and reproducibility

For every retrieval retain a credential-free canonical request, requested and returned coverage, retrieval UTC, upstream publication/revision time if present, product/granule identifiers, response headers relevant to versioning, content SHA-256, original bytes, terms/citation snapshot, and adapter version. A checksum identifies bytes; it does not establish scientific truth. Keep original asset immutable and create new assets on source revision. Derived outputs reference every input asset and a versioned algorithm/environment.

Distinguish observation time, interval support, source publication time, ingestion time, and analysis time. Track original coordinates/CRS/datum and transformed references. For spatial aggregation record clipping geometry, grid cell support, area weighting, masking, and fraction observed. Preserve original raw sentinels while normalizing to null with a reason in measurements. No interpolation by default; if introduced later, label values as derived and validate its uncertainty.

All public-source data still need attribution and product-specific rights review. Public access is not automatic permission to redistribute imagery, train a model, or publish partner records. Unknown terms block redistribution/training. Catalog URLs are documentation/access roots, not credentials or a guarantee that all data routes work. Rate limits and access terms must be rechecked at adapter implementation.

## First evidence packet

Use a bounded historical region/date window and explicit variables. For POWER and selected USGS stations, retain one small original response, metadata, QA interpretation, normalization output, independent reference calculation, and reproducible request manifest outside public Git unless redistribution is approved. Test gaps, provisional values, source revision, unit mismatch and incomplete intervals. Compare station and grid values as different measurement supports; never declare one identical to the other. No source availability, value, benchmark, or station ID should be invented to fill the packet.
