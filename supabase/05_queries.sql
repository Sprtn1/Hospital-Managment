

select a.appointment_datetime, p.name as patient, d.name as doctor,
       dep.department_name, a.reason_for_visit
from public.appointment a
join public.patient p on p.patient_id = a.patient_id
join public.doctor d on d.doctor_id = a.doctor_id
join public.department dep on dep.department_id = d.department_id
where a.status = 'Scheduled'
order by a.appointment_datetime;

select p.patient_id, p.name, count(a.admission_id) as admissions
from public.patient p
left join public.admission a on a.patient_id = p.patient_id
group by p.patient_id, p.name
order by admissions desc, p.patient_id;

select dep.department_name,
       count(*) as bills,
       sum(b.total_amount) as billed,
       sum(coalesce(paid.amount, 0)) as collected
from public.bill b
left join public.appointment ap on ap.appointment_id = b.appointment_id
left join public.admission ad on ad.admission_id = b.admission_id
left join public.prescription pr on pr.prescription_id = b.prescription_id
left join (select bill_id, sum(amount_paid) as amount
           from public.payment group by bill_id) paid on paid.bill_id = b.bill_id
join public.doctor d on d.doctor_id = coalesce(ap.doctor_id, ad.doctor_id, pr.doctor_id)
join public.department dep on dep.department_id = d.department_id
group by dep.department_name
order by billed desc;

select d1.name as doctor_1, d2.name as doctor_2, dep.department_name
from public.doctor d1
join public.doctor d2 on d1.department_id = d2.department_id
                     and d1.doctor_id < d2.doctor_id
join public.department dep on dep.department_id = d1.department_id;

select dep.department_name, count(*) as appointments
from public.appointment a
join public.doctor d on d.doctor_id = a.doctor_id
join public.department dep on dep.department_id = d.department_id
group by dep.department_name
having count(*) > 1;

select 'Appointment' as event, appointment_datetime::date as event_date, reason_for_visit as detail
from public.appointment where patient_id = 1
union all
select 'Admission', admission_date, 'Room ' || room_number
from public.admission where patient_id = 1
union all
select 'Medical record', record_date, diagnosis
from public.medical_record where patient_id = 1
order by event_date;

select patient_id from public.admission
intersect
select patient_id from public.prescription
order by patient_id;

select p.name from public.patient p
where p.patient_id in (
    select patient_id from public.appointment
    except
    select patient_id from public.prescription);


select name, phone_number
from public.patient
where patient_id in (select patient_id from public.bill where payment_status <> 'Paid')
order by name;

select medication_name, quantity_available
from public.medication
where medication_id not in (select medication_id from public.prescription_item);

select p.name, m.record_date, m.diagnosis
from public.medical_record m
join public.patient p on p.patient_id = m.patient_id
where m.record_date = (select max(m2.record_date)
                       from public.medical_record m2
                       where m2.patient_id = m.patient_id)
order by p.name;

select p.name
from public.patient p
where exists (select 1 from public.admission a
              where a.patient_id = p.patient_id and a.discharge_date is null);

select d.name, d.specialization
from public.doctor d
where not exists (select 1 from public.prescription pr where pr.doctor_id = d.doctor_id);

select medication_name, quantity_available
from public.medication
where quantity_available < (select avg(quantity_available) from public.medication)
order by quantity_available;

select d.name
from public.doctor d
where exists (select 1 from public.appointment a where a.doctor_id = d.doctor_id)
  and not exists (
        select 1 from public.appointment a
        where a.doctor_id = d.doctor_id
          and not exists (select 1 from public.medical_record m
                          where m.doctor_id = d.doctor_id
                            and m.patient_id = a.patient_id))
order by d.name;

begin;
insert into public.patient (name, date_of_birth, gender, phone_number, address, blood_type, emergency_contact)
values ('Nadine Karam', '1999-02-14', 'Female', '71-222-307', 'Zahle', 'B+', 'Fadi Karam 03-441-207');

update public.appointment
set status = 'Cancelled'
where appointment_id = 6;

select appointment_id, status from public.appointment where appointment_id = 6;

delete from public.patient where phone_number = '71-222-307';

select count(*) as patients from public.patient;
rollback;
