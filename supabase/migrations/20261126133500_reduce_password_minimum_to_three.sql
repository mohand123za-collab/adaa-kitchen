CREATE OR REPLACE FUNCTION public.setup_adaa_users(p_chair_name text, p_chair_username text, p_chair_password text, p_director_name text, p_director_username text, p_director_password text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, extensions AS $$
BEGIN
  IF length(coalesce(p_chair_password,'')) < 3 OR length(coalesce(p_director_password,'')) < 3 THEN
    RAISE EXCEPTION 'يجب أن تتكون كلمة المرور من 3 أحرف أو أرقام على الأقل.';
  END IF;
  IF EXISTS (SELECT 1 FROM public.app_users WHERE role IN ('chair','director')) THEN
    RAISE EXCEPTION 'تم إعداد الحسابات مسبقًا';
  END IF;
  INSERT INTO public.app_users(name,username,role,password_hash)
  VALUES
    (p_chair_name,p_chair_username,'chair',extensions.crypt(p_chair_password,extensions.gen_salt('bf'))),
    (p_director_name,p_director_username,'director',extensions.crypt(p_director_password,extensions.gen_salt('bf')));
END $$;
