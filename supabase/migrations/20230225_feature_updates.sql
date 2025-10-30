-- Add category to campaigns
ALTER TABLE public.campaigns ADD COLUMN category TEXT;

-- Add daily_goal to tasks
ALTER TABLE public.tasks ADD COLUMN daily_goal INTEGER;

-- Create badges table
CREATE TABLE public.badges (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  image_url TEXT
);

-- Create user_badges table
CREATE TABLE public.user_badges (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles NOT NULL,
  badge_id UUID REFERENCES public.badges NOT NULL,
  earned_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, badge_id)
);

-- Add RLS policies for new tables
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read access on badges" ON public.badges FOR SELECT USING (true);
CREATE POLICY "Allow users to read their own badges" ON public.user_badges FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Allow users to insert their own badges" ON public.user_badges FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Function to check and award badges
CREATE OR REPLACE FUNCTION check_and_award_badges()
RETURNS TRIGGER AS $$
DECLARE
  total_completed INTEGER;
  streak INTEGER;
  badge_10_tasks_id UUID;
  badge_50_tasks_id UUID;
  badge_7_day_streak_id UUID;
  badge_30_day_streak_id UUID;
BEGIN
  -- Get badge UUIDs by name
  SELECT id INTO badge_10_tasks_id FROM public.badges WHERE name = '10 Tasks Completed';
  SELECT id INTO badge_50_tasks_id FROM public.badges WHERE name = '50 Tasks Completed';
  SELECT id INTO badge_7_day_streak_id FROM public.badges WHERE name = '7 Day Streak';
  SELECT id INTO badge_30_day_streak_id FROM public.badges WHERE name = '30 Day Streak';

  -- Calculate total completed tasks
  SELECT COUNT(*) INTO total_completed
  FROM public.user_tasks
  WHERE user_id = NEW.user_id AND is_completed = true;

  -- Calculate current streak (simplified version)
  SELECT COALESCE(MAX(consecutive_days), 0) INTO streak
  FROM (
    SELECT user_id, DATE(completed_at) as completion_date,
           DATE(completed_at) - CAST(ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY DATE(completed_at)) AS INTEGER) AS grp
    FROM public.user_tasks
    WHERE user_id = NEW.user_id AND is_completed = true
  ) sub
  GROUP BY user_id, grp
  ORDER BY MAX(completion_date) DESC
  LIMIT 1;

  -- Award badges based on completed tasks
  IF total_completed >= 10 AND NOT EXISTS (SELECT 1 FROM public.user_badges WHERE user_id = NEW.user_id AND badge_id = badge_10_tasks_id) THEN
    INSERT INTO public.user_badges (user_id, badge_id) VALUES (NEW.user_id, badge_10_tasks_id);
  END IF;

  IF total_completed >= 50 AND NOT EXISTS (SELECT 1 FROM public.user_badges WHERE user_id = NEW.user_id AND badge_id = badge_50_tasks_id) THEN
    INSERT INTO public.user_badges (user_id, badge_id) VALUES (NEW.user_id, badge_50_tasks_id);
  END IF;

  -- Award badges based on streak
  IF streak >= 7 AND NOT EXISTS (SELECT 1 FROM public.user_badges WHERE user_id = NEW.user_id AND badge_id = badge_7_day_streak_id) THEN
    INSERT INTO public.user_badges (user_id, badge_id) VALUES (NEW.user_id, badge_7_day_streak_id);
  END IF;

  IF streak >= 30 AND NOT EXISTS (SELECT 1 FROM public.user_badges WHERE user_id = NEW.user_id AND badge_id = badge_30_day_streak_id) THEN
    INSERT INTO public.user_badges (user_id, badge_id) VALUES (NEW.user_id, badge_30_day_streak_id);
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to check and award badges on task completion
CREATE TRIGGER on_task_completion
AFTER UPDATE OF is_completed ON public.user_tasks
FOR EACH ROW
WHEN (OLD.is_completed = false AND NEW.is_completed = true)
EXECUTE FUNCTION check_and_award_badges();

-- Insert some sample badges (let id be generated)
INSERT INTO public.badges (name, description, image_url) VALUES
('10 Tasks Completed', 'Completed 10 Zikr tasks', 'https://example.com/badges/10_tasks.png'),
('50 Tasks Completed', 'Completed 50 Zikr tasks', 'https://example.com/badges/50_tasks.png'),
('7 Day Streak', 'Completed tasks for 7 consecutive days', 'https://example.com/badges/7_day_streak.png'),
('30 Day Streak', 'Completed tasks for 30 consecutive days', 'https://example.com/badges/30_day_streak.png');
