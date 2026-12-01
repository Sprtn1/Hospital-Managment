
begin;
insert into public.bill (patient_id, appointment_id, total_amount, issue_date)
values (5, 5, 40.00, '2026-11-20');

insert into public.payment (bill_id, payment_date, amount_paid, payment_method)
values (currval(pg_get_serial_sequence('public.bill', 'bill_id')), '2026-11-20', 40.00, 'Cash');
commit;

select bill_id, patient_id, appointment_id, total_amount, payment_status
from public.bill where appointment_id = 5;

begin;
delete from public.payment where bill_id = 2;
select bill_id, payment_status from public.bill where bill_id = 2;
rollback;
select bill_id, payment_status from public.bill where bill_id = 2;

do $$
begin
    insert into public.appointment (patient_id, doctor_id, appointment_datetime, reason_for_visit, status)
    values (2, 5, '2026-12-05 09:00:00+02', 'Pre-admission check', 'Scheduled');
    insert into public.admission (patient_id, doctor_id, room_number, admission_date)
    values (2, 5, 'A201', '2026-12-05');
exception when others then
    raise notice 'TX3: admission refused (%); the whole transaction was rolled back', sqlerrm;
end
$$;
select count(*) as appointments from public.appointment;

begin;
insert into public.appointment (patient_id, doctor_id, appointment_datetime, reason_for_visit, status)
values (2, 5, '2026-12-05 09:00:00+02', 'Pre-admission check', 'Scheduled');
savepoint before_admission;
insert into public.admission (patient_id, doctor_id, room_number, admission_date)
values (2, 5, 'A202', '2026-12-05');
select room_number, availability_status from public.room where room_number = 'A202';
rollback to savepoint before_admission;
select room_number, availability_status from public.room where room_number = 'A202';
select count(*) as appointments_in_this_transaction from public.appointment;
rollback;

begin;
call private.record_payment(2, 200.00, 'Card', '2026-11-30');
select bill_id, payment_status from public.bill where bill_id = 2;
do $$
begin
    call private.record_payment(2, 400.00, 'Card', '2026-11-30');
exception when others then
    raise notice 'TX5: second payment refused by the procedure (%)', sqlerrm;
end
$$;
rollback;
