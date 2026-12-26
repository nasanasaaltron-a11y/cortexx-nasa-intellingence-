-- Empty foundation schema. Run only in a disposable local database for validation.
-- No users, sources, measurements, or application grants are seeded.
begin;

create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
do $$
begin
  if not exists (
    select 1 from pg_extension e join pg_namespace n on n.oid = e.extnamespace
    where e.extname = 'postgis' and n.nspname = 'extensions'
  ) then
    raise exception 'PostGIS must be in extensions; use a fresh disposable database';
  end if;
end $$;
create schema app;
revoke all on schema app from public;
alter default privileges in schema app revoke all on tables from public;
alter default privileges in schema app revoke all on sequences from public;
alter default privileges in schema app revoke execute on functions from public;

create table app.organization (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(name) between 1 and 200),
  created_at timestamptz not null default now()
);
create table app.app_user (
  id uuid primary key default gen_random_uuid(),
  external_subject text not null unique,
  disabled_at timestamptz,
  created_at timestamptz not null default now()
);
create table app.membership (
  organization_id uuid not null references app.organization(id),
  user_id uuid not null references app.app_user(id),
  role text not null check (role in ('owner','admin','analyst','viewer')),
  disabled_at timestamptz,
  primary key (organization_id,user_id)
);
create index membership_user_idx on app.membership(user_id,organization_id);

create table app.source (
  id uuid primary key default gen_random_uuid(),
  catalog_key text not null unique,
  publisher text not null,
  name text not null,
  documentation_url text not null check (documentation_url like 'https://%'),
  status text not null check (status in ('candidate','blocked','admitted','retired'))
);
create table app.source_version (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references app.source(id),
  version_label text not null,
  metadata jsonb not null check (jsonb_typeof(metadata) = 'object'),
  license_status text not null check (license_status in ('unknown','reviewed','restricted')),
  license_url text,
  validation_status text not null check (validation_status in ('documentation_only','sample_checked','scientifically_reviewed')),
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (source_id,version_label)
);
create table app.unit (
  id text primary key,
  symbol text not null,
  dimension text not null,
  definition text not null
);
create table app.variable (
  id text primary key,
  definition text not null,
  canonical_unit_id text not null references app.unit(id),
  temporal_semantics text not null check (temporal_semantics in ('instant','mean','minimum','maximum','sum','rate','category'))
);
create index variable_unit_idx on app.variable(canonical_unit_id);
create table app.source_variable (
  id uuid primary key default gen_random_uuid(),
  source_version_id uuid not null references app.source_version(id),
  variable_id text not null references app.variable(id),
  source_name text not null,
  source_unit_id text not null references app.unit(id),
  decode_spec jsonb not null check (jsonb_typeof(decode_spec) = 'object'),
  unique (source_version_id,source_name),
  unique (source_version_id,id)
);
create index source_variable_variable_idx on app.source_variable(variable_id);
create index source_variable_unit_idx on app.source_variable(source_unit_id);

create table app.ingestion_run (
  id uuid primary key default gen_random_uuid(),
  source_version_id uuid not null references app.source_version(id),
  request_sha256 text not null check (request_sha256 ~ '^[0-9a-f]{64}$'),
  canonical_request jsonb not null check (jsonb_typeof(canonical_request) = 'object'),
  adapter_version text not null,
  status text not null check (status in ('queued','running','succeeded','partial','failed','cancelled')),
  attempt integer not null default 1 check (attempt > 0),
  started_at timestamptz,
  finished_at timestamptz,
  error_code text,
  unique (source_version_id,request_sha256,adapter_version,attempt),
  unique (source_version_id,id),
  check (finished_at is null or (started_at is not null and finished_at >= started_at))
);
create index ingestion_status_idx on app.ingestion_run(status,started_at);
create table app.asset (
  id uuid primary key default gen_random_uuid(),
  source_version_id uuid not null,
  ingestion_run_id uuid not null,
  upstream_id text not null,
  public_source_url text not null check (public_source_url like 'https://%'),
  object_key text not null unique,
  sha256 text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  byte_size bigint not null check (byte_size >= 0),
  media_type text not null,
  retrieved_at timestamptz not null,
  source_published_at timestamptz,
  provenance jsonb not null check (jsonb_typeof(provenance) = 'object'),
  foreign key (source_version_id,ingestion_run_id) references app.ingestion_run(source_version_id,id),
  unique (source_version_id,upstream_id,sha256),
  unique (source_version_id,id)
);
create index asset_run_idx on app.asset(ingestion_run_id);
create index asset_hash_idx on app.asset(sha256);
create table app.asset_lineage (
  parent_asset_id uuid not null references app.asset(id),
  child_asset_id uuid not null references app.asset(id),
  relation text not null check (relation in ('derived_from','supersedes')),
  primary key (child_asset_id,parent_asset_id,relation),
  check (parent_asset_id <> child_asset_id)
);
create index asset_lineage_parent_idx on app.asset_lineage(parent_asset_id);
create table app.observation (
  id uuid primary key default gen_random_uuid(),
  source_version_id uuid not null,
  asset_id uuid not null,
  locator text not null,
  observed_start timestamptz not null,
  observed_end timestamptz not null,
  source_time_standard text not null,
  original_time_label text not null,
  footprint extensions.geometry(Geometry,4326),
  spatial_reference jsonb not null check (jsonb_typeof(spatial_reference) = 'object'),
  support_kind text not null check (support_kind in ('station','grid_cell','swath','region','non_earth')),
  qa_status text not null check (qa_status in ('pass','suspect','reject','unknown')),
  qa_flags jsonb not null default '{}'::jsonb,
  foreign key (source_version_id,asset_id) references app.asset(source_version_id,id),
  unique (asset_id,locator),
  unique (source_version_id,id),
  check (observed_end >= observed_start),
  check ((support_kind = 'non_earth' and footprint is null) or (support_kind <> 'non_earth' and footprint is not null)),
  check (footprint is null or (not extensions.st_isempty(footprint) and extensions.st_isvalid(footprint)))
);
create index observation_time_idx on app.observation(observed_start,observed_end);
create index observation_footprint_idx on app.observation using gist(footprint);
create table app.measurement (
  id uuid primary key default gen_random_uuid(),
  source_version_id uuid not null,
  observation_id uuid not null,
  source_variable_id uuid not null,
  normalized_unit_id text not null references app.unit(id),
  value double precision,
  missing_reason text,
  qa_status text not null check (qa_status in ('pass','suspect','reject','unknown')),
  uncertainty jsonb,
  normalization_version text not null,
  foreign key (source_version_id,observation_id) references app.observation(source_version_id,id),
  foreign key (source_version_id,source_variable_id) references app.source_variable(source_version_id,id),
  unique (observation_id,source_variable_id),
  check ((value is null) = (missing_reason is not null)),
  check (missing_reason is null or length(missing_reason) > 0),
  check (value is null or value not in ('NaN'::double precision,'Infinity'::double precision,'-Infinity'::double precision))
);
create index measurement_variable_idx on app.measurement(source_version_id,source_variable_id);
create index measurement_observation_idx on app.measurement(source_version_id,observation_id);
create index measurement_unit_idx on app.measurement(normalized_unit_id);

create table app.analysis_method (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  version text not null,
  code_sha256 text not null check (code_sha256 ~ '^[0-9a-f]{64}$'),
  specification jsonb not null,
  unique (name,version)
);
create table app.analysis_run (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references app.organization(id),
  requested_by uuid not null references app.app_user(id),
  method_id uuid not null references app.analysis_method(id),
  parameters jsonb not null,
  environment_manifest jsonb not null,
  status text not null check (status in ('queued','running','succeeded','partial','failed','cancelled')),
  created_at timestamptz not null default now(),
  unique (organization_id,id)
);
create index analysis_user_idx on app.analysis_run(requested_by);
create index analysis_method_idx on app.analysis_run(method_id);
create table app.analysis_input (
  organization_id uuid not null,
  analysis_run_id uuid not null,
  asset_id uuid not null references app.asset(id),
  selector jsonb not null,
  primary key (organization_id,analysis_run_id,asset_id),
  foreign key (organization_id,analysis_run_id) references app.analysis_run(organization_id,id)
);
create index analysis_input_asset_idx on app.analysis_input(asset_id);
create table app.analysis_output (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  analysis_run_id uuid not null,
  output_version integer not null check (output_version > 0),
  object_key text not null unique,
  sha256 text not null check (sha256 ~ '^[0-9a-f]{64}$'),
  summary jsonb not null,
  created_at timestamptz not null default now(),
  foreign key (organization_id,analysis_run_id) references app.analysis_run(organization_id,id),
  unique (organization_id,analysis_run_id,output_version)
);

create table app.conversation (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references app.organization(id),
  created_by uuid not null references app.app_user(id),
  title text not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz,
  unique (organization_id,id)
);
create index conversation_user_idx on app.conversation(created_by);
create index conversation_org_time_idx on app.conversation(organization_id,created_at);
create table app.message (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  conversation_id uuid not null,
  sequence_number integer not null check (sequence_number >= 0),
  role text not null check (role in ('user','assistant','tool')),
  content jsonb not null,
  created_at timestamptz not null default now(),
  foreign key (organization_id,conversation_id) references app.conversation(organization_id,id),
  unique (organization_id,conversation_id,sequence_number),
  unique (organization_id,conversation_id,id)
);
create table app.tool_execution (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null,
  conversation_id uuid not null,
  message_id uuid,
  analysis_run_id uuid,
  tool_name text not null,
  tool_version text not null,
  redacted_arguments jsonb not null,
  model_manifest jsonb,
  status text not null check (status in ('proposed','rejected','running','succeeded','partial','failed','cancelled')),
  started_at timestamptz,
  finished_at timestamptz,
  error_code text,
  foreign key (organization_id,conversation_id) references app.conversation(organization_id,id),
  foreign key (organization_id,conversation_id,message_id) references app.message(organization_id,conversation_id,id),
  foreign key (organization_id,analysis_run_id) references app.analysis_run(organization_id,id),
  check (finished_at is null or (started_at is not null and finished_at >= started_at))
);
create index tool_message_idx on app.tool_execution(organization_id,conversation_id,message_id);
create index tool_analysis_idx on app.tool_execution(organization_id,analysis_run_id);

create table app.evaluation_dataset (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  version text not null,
  manifest_sha256 text not null check (manifest_sha256 ~ '^[0-9a-f]{64}$'),
  rights_manifest jsonb not null,
  split_specification jsonb not null,
  unique (name,version)
);
create table app.evaluation_case (
  id uuid primary key default gen_random_uuid(),
  dataset_id uuid not null references app.evaluation_dataset(id),
  case_key text not null,
  split text not null check (split in ('train','dev','test','stress')),
  group_key text not null,
  reference_manifest jsonb not null,
  unique (dataset_id,case_key),
  unique (dataset_id,id)
);
create table app.evaluation_run (
  id uuid primary key default gen_random_uuid(),
  dataset_id uuid not null references app.evaluation_dataset(id),
  system_manifest jsonb not null,
  started_at timestamptz not null,
  finished_at timestamptz,
  unique (dataset_id,id),
  check (finished_at is null or finished_at >= started_at)
);
create table app.evaluation_result (
  dataset_id uuid not null,
  run_id uuid not null,
  case_id uuid not null,
  metric text not null,
  value double precision,
  verdict text not null check (verdict in ('pass','fail','unknown','not_applicable')),
  evidence jsonb not null,
  primary key (run_id,case_id,metric),
  foreign key (dataset_id,run_id) references app.evaluation_run(dataset_id,id),
  foreign key (dataset_id,case_id) references app.evaluation_case(dataset_id,id),
  check (value is null or value not in ('NaN'::double precision,'Infinity'::double precision,'-Infinity'::double precision))
);
create index evaluation_result_run_idx on app.evaluation_result(dataset_id,run_id);
create index evaluation_result_case_idx on app.evaluation_result(dataset_id,case_id);
create table app.audit_event (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references app.organization(id),
  actor_user_id uuid references app.app_user(id),
  event_type text not null,
  subject_type text not null,
  subject_id text,
  request_id uuid,
  occurred_at timestamptz not null default now(),
  redacted_metadata jsonb not null default '{}'::jsonb
);
create index audit_org_time_idx on app.audit_event(organization_id,occurred_at);
create index audit_actor_idx on app.audit_event(actor_user_id);

-- Append-only integrity. Privileged maintenance is a separately audited workflow.
create function app.reject_mutation() returns trigger
language plpgsql security invoker set search_path = pg_catalog as $$
begin
  raise exception 'append-only relation: create a new version instead';
end $$;

do $$
declare relation_name text;
begin
  foreach relation_name in array array[
    'source_version','source_variable','asset','asset_lineage','observation','measurement',
    'analysis_method','analysis_input','analysis_output','evaluation_dataset',
    'evaluation_case','evaluation_result','audit_event'
  ] loop
    execute format('create trigger immutable_rows before update or delete on app.%I for each row execute function app.reject_mutation()', relation_name);
    execute format('create trigger immutable_truncate before truncate on app.%I for each statement execute function app.reject_mutation()', relation_name);
  end loop;
  for relation_name in select tablename from pg_tables where schemaname = 'app' loop
    execute format('alter table app.%I enable row level security',relation_name);
    execute format('alter table app.%I force row level security',relation_name);
  end loop;
end $$;

revoke all on all tables in schema app from public;
revoke all on all sequences in schema app from public;
revoke execute on all functions in schema app from public;
-- No policies: deliberate default deny. Runtime grants/policies require a later migration.
commit;
