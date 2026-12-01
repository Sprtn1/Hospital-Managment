
create schema if not exists test;
grant usage on schema test to public;

create or replace function test.blocked(label text, what text, stmt text, expected text)
returns text language plpgsql as $$
begin
    execute stmt;
    return format('FAIL  %s  %s  (it was accepted)', label, what);
exception when others then
    if sqlstate = expected or sqlerrm ilike '%' || expected || '%' then
        return format('PASS  %s  %s  [stopped: %s]', label, what, sqlerrm);
    end if;
    return format('FAIL  %s  %s  (stopped for another reason: %s)', label, what, sqlerrm);
end $$;

create or replace function test.allowed(label text, what text, stmt text)
returns text language plpgsql as $$
begin
    execute stmt;
    return format('PASS  %s  %s', label, what);
exception when others then
    return format('FAIL  %s  %s  (%s)', label, what, sqlerrm);
end $$;

create or replace function test.equals(label text, what text, query text, expected text)
returns text language plpgsql as $$
declare
    actual text;
begin
    execute query into actual;
    if actual is not distinct from expected then
        return format('PASS  %s  %s  [%s]', label, what, actual);
    end if;
    return format('FAIL  %s  %s  (expected %s, got %s)', label, what, expected, actual);
exception when others then
    return format('FAIL  %s  %s  (%s)', label, what, sqlerrm);
end $$;

grant execute on all functions in schema test to public;
