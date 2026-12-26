-- Synthetic metadata only, rolled back. Never run against a hosted database.
begin;
do $$
declare r record; n bigint;
begin
  for r in select tablename from pg_tables where schemaname = 'app' loop
    execute format('select count(*) from app.%I',r.tablename) into n;
    if n <> 0 then raise exception 'Expected empty table %',r.tablename; end if;
  end loop;
  select count(*) into n from pg_tables where schemaname='app';
  if n <> 25 then raise exception 'Expected 25 application tables, got %',n; end if;
  if exists (select 1 from pg_class c join pg_namespace s on s.oid=c.relnamespace
      where s.nspname='app' and c.relkind='r' and (not c.relrowsecurity or not c.relforcerowsecurity)) then
    raise exception 'Missing enabled/forced RLS';
  end if;
  if exists (select 1 from pg_policies where schemaname='app') then
    raise exception 'Foundation unexpectedly contains runtime policies';
  end if;
  if exists (select 1 from pg_class c join pg_namespace s on s.oid=c.relnamespace,
      lateral aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) a
      where s.nspname='app' and c.relkind='r' and a.grantee=0) then
    raise exception 'PUBLIC table privilege found';
  end if;
  if exists (select 1 from pg_namespace s,
      lateral aclexplode(coalesce(s.nspacl,acldefault('n',s.nspowner))) a
      where s.nspname='app' and a.grantee=0) then
    raise exception 'PUBLIC schema privilege found';
  end if;
  raise notice 'PASS: 25 empty tables, enabled/forced RLS, no policies or PUBLIC table/schema grants';
end $$;

do $$
declare org_a uuid; org_b uuid; usr uuid; conv uuid; src uuid; ver uuid; denied boolean;
begin
  insert into app.organization(name) values ('SYNTHETIC TEST A') returning id into org_a;
  insert into app.organization(name) values ('SYNTHETIC TEST B') returning id into org_b;
  insert into app.app_user(external_subject) values ('synthetic-test-subject') returning id into usr;
  insert into app.conversation(organization_id,created_by,title) values (org_a,usr,'SYNTHETIC') returning id into conv;
  denied := false;
  begin
    insert into app.message(organization_id,conversation_id,sequence_number,role,content)
      values (org_b,conv,0,'user','{}');
  exception when foreign_key_violation then denied := true;
  end;
  if not denied then raise exception 'Cross-tenant message was accepted'; end if;
  denied := false;
  begin
    insert into app.membership(organization_id,user_id,role) values (org_a,usr,'superuser');
  exception when check_violation then denied := true;
  end;
  if not denied then raise exception 'Invalid membership role was accepted'; end if;
  insert into app.source(catalog_key,publisher,name,documentation_url,status)
    values ('synthetic-test','SYNTHETIC','SYNTHETIC','https://example.invalid','candidate') returning id into src;
  insert into app.source_version(source_id,version_label,metadata,license_status,validation_status)
    values (src,'synthetic','{}','unknown','documentation_only') returning id into ver;
  denied := false;
  begin
    update app.source_version set version_label='changed' where id=ver;
  exception when raise_exception then denied := true;
  end;
  if not denied then raise exception 'Immutable metadata was changed'; end if;
  denied := false;
  begin
    delete from app.source_version where id=ver;
  exception when raise_exception then denied := true;
  end;
  if not denied then raise exception 'Immutable metadata was deleted'; end if;
  denied := false;
  begin
    truncate app.audit_event;
  exception when raise_exception then denied := true;
  end;
  if not denied then raise exception 'Immutable audit relation was truncated'; end if;
  raise notice 'PASS: cross-tenant message FK, membership role constraint, append-only update/delete/truncate';
end $$;

create role cortexx_validation_reader nologin;
grant usage on schema app to cortexx_validation_reader;
grant select,insert on app.organization to cortexx_validation_reader;
set local role cortexx_validation_reader;
do $$
declare n bigint; denied boolean := false;
begin
  select count(*) into n from app.organization;
  if n <> 0 then raise exception 'Default-deny RLS leaked rows'; end if;
  begin
    insert into app.organization(name) values ('SYNTHETIC DENIED');
  exception when insufficient_privilege then denied := true;
  end;
  if not denied then raise exception 'Default-deny RLS allowed insert'; end if;
  if exists (select 1 from pg_roles where rolname=current_user and (rolsuper or rolbypassrls)) then
    raise exception 'RLS test role is privileged';
  end if;
  raise notice 'PASS: nonprivileged role sees zero rows and cannot insert despite table grants';
end $$;
reset role;
rollback;

-- Verify rollback left no synthetic metadata or test role behind.
do $$
declare r record; n bigint;
begin
  for r in select tablename from pg_tables where schemaname='app' loop
    execute format('select count(*) from app.%I',r.tablename) into n;
    if n <> 0 then raise exception 'Test data persisted in %',r.tablename; end if;
  end loop;
  if exists (select 1 from pg_roles where rolname='cortexx_validation_reader') then
    raise exception 'Test role persisted after rollback';
  end if;
  raise notice 'PASS: all 25 application tables empty after rollback; test role absent';
end $$;
