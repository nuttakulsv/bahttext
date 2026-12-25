-- select bahttext(121.50);  -- หนึ่งร้อยยี่สิบเอ็ดบาทห้าสิบสตางค์
create or replace function bahttext(amount numeric) returns text
language plpgsql immutable strict parallel safe as $$
declare
  digits constant text[] := array['หนึ่ง','สอง','สาม','สี่','ห้า','หก','เจ็ด','แปด','เก้า'];
  places constant text[] := array['','สิบ','ร้อย','พัน','หมื่น','แสน'];
  rounded numeric;
  parts text[];
  answer text := '';
  part text;
  words text;
  digit int;
  place int;
begin
  if amount in ('NaN', 'Infinity', '-Infinity') then
    raise exception 'not an amount: %', amount using errcode = '22023';
  end if;
  if abs(amount) >= 1e60 then raise exception 'amount is too long' using errcode = '22003'; end if;
  rounded := round(abs(amount), 2);
  if rounded = 0 then return 'ศูนย์บาทถ้วน'; end if;
  parts := string_to_array(rounded::text, '.');

  for part_no in 1..2 loop
    part := ltrim(parts[part_no], '0');
    words := '';
    for i in 1..length(part) loop
      digit := substr(part, i, 1)::int;
      place := (length(part) - i) % 6;
      words := words || case
        when digit = 0 then ''
        when place = 0 and digit = 1 and words <> '' then 'เอ็ด'
        when place = 1 and digit = 1 then 'สิบ'
        when place = 1 and digit = 2 then 'ยี่สิบ'
        else digits[digit] || places[place + 1]
      end;
      if place = 0 and i < length(part) then words := words || 'ล้าน'; end if;
    end loop;
    if part_no = 1 and words <> '' then answer := words || 'บาท';
    elsif part_no = 2 then answer := answer || case when words = '' then 'ถ้วน' else words || 'สตางค์' end;
    end if;
  end loop;
  return case when amount < 0 then 'ลบ' else '' end || answer;
end $$;
