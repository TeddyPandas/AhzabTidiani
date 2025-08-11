CREATE OR REPLACE FUNCTION get_silsila_chain(user_id_input UUID)
RETURNS TABLE(id UUID, user_id UUID, teacher_id UUID, created_at TIMESTAMPTZ, level INT) AS $$
BEGIN
    RETURN QUERY
    WITH RECURSIVE silsila_chain AS (
        SELECT s.id, s.user_id, s.teacher_id, s.created_at, 1 as level
        FROM public.silsila s
        WHERE s.user_id = user_id_input

        UNION ALL

        SELECT s.id, s.user_id, s.teacher_id, s.created_at, sc.level + 1
        FROM public.silsila s
        JOIN silsila_chain sc ON s.user_id = sc.teacher_id
    )
    SELECT * FROM silsila_chain;
END;
$$ LANGUAGE plpgsql;
