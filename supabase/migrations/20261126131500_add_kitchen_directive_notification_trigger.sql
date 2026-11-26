CREATE OR REPLACE FUNCTION public.notify_chair_on_directive()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NEW.directive IS NOT NULL AND btrim(NEW.directive) <> '' AND (TG_OP = 'INSERT' OR coalesce(OLD.directive,'') IS DISTINCT FROM NEW.directive) THEN
    INSERT INTO public.notifications (recipient_id,type,title,message,teacher_id,evaluation_id)
    SELECT u.id,'directive','توجيه تشغيلي جديد','أضيف توجيه تشغيلي للعامل: ' || coalesce(t.name,'غير معروف'),NEW.teacher_id,NEW.id
    FROM public.app_users u LEFT JOIN public.teachers t ON t.id=NEW.teacher_id
    WHERE u.role IN ('chair','director') AND u.id <> NEW.evaluator_id;
  END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS evaluations_directive_notification ON public.evaluations;
CREATE TRIGGER evaluations_directive_notification
AFTER INSERT OR UPDATE OF directive ON public.evaluations
FOR EACH ROW EXECUTE FUNCTION public.notify_chair_on_directive();
