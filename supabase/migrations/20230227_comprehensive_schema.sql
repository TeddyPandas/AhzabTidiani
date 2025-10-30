-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create profiles table (extends Supabase Auth users)
CREATE TABLE public.profiles (
    id UUID REFERENCES auth.users NOT NULL PRIMARY KEY,
    display_name TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create campaigns table
CREATE TABLE public.campaigns (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_by UUID REFERENCES public.profiles NOT NULL,
    category TEXT,
    is_public BOOLEAN DEFAULT true,
    access_code TEXT,
    is_weekly BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create tasks table
CREATE TABLE public.tasks (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    campaign_id UUID REFERENCES public.campaigns NOT NULL,
    name TEXT NOT NULL,
    total_number INTEGER NOT NULL,
    remaining_number INTEGER NOT NULL,
    daily_goal INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create user_tasks table (for subscriptions and progress tracking)
CREATE TABLE public.user_tasks (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles NOT NULL,
    task_id UUID REFERENCES public.tasks NOT NULL,
    number_completed INTEGER NOT NULL DEFAULT 0,
    is_completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, task_id)
);

-- Create badges table
CREATE TABLE public.badges (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    image_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create user_badges table
CREATE TABLE public.user_badges (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles NOT NULL,
    badge_id UUID REFERENCES public.badges NOT NULL,
    earned_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, badge_id)
);

-- Create daily_zikr table for tracking daily progress
CREATE TABLE public.daily_zikr (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles NOT NULL,
    date DATE NOT NULL,
    count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, date)
);

-- Define ENUM for wazifa_place_type
DO $$ BEGIN
    CREATE TYPE public.wazifa_place_type AS ENUM ('Zawyia', 'Ziara');
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- Create wazifa_places table
CREATE TABLE public.wazifa_places (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    photo_url TEXT,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    address TEXT,
    type public.wazifa_place_type NOT NULL DEFAULT 'Zawyia', -- Added type column
    created_by UUID REFERENCES public.profiles,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Set up Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_zikr ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wazifa_places ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Allow public read access on profiles" ON public.profiles FOR SELECT USING (true);
CREATE POLICY "Allow users to update their own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Allow users to read public campaigns" ON public.campaigns FOR SELECT USING (is_public = true OR auth.uid() = created_by);
CREATE POLICY "Allow users to read private campaigns with access code" ON public.campaigns FOR SELECT USING (
    is_public = false AND 
    (auth.uid() = created_by OR access_code = current_setting('app.current_access_code', true))
);
CREATE POLICY "Allow authenticated users to insert campaigns" ON public.campaigns FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow users to update their own campaigns" ON public.campaigns FOR UPDATE USING (auth.uid() = created_by);

CREATE POLICY "Allow public read access on tasks" ON public.tasks FOR SELECT USING (true);
CREATE POLICY "Allow authenticated users to insert tasks" ON public.tasks FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow users to update tasks of their campaigns" ON public.tasks FOR UPDATE USING (
    auth.uid() = (SELECT created_by FROM public.campaigns WHERE id = campaign_id)
);

CREATE POLICY "Allow users to read their own user_tasks" ON public.user_tasks FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Allow users to insert their own user_tasks" ON public.user_tasks FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Allow users to update their own user_tasks" ON public.user_tasks FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Allow public read access on badges" ON public.badges FOR SELECT USING (true);

CREATE POLICY "Allow users to read their own badges" ON public.user_badges FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Allow users to insert their own badges" ON public.user_badges FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Allow users to read their own daily_zikr" ON public.daily_zikr FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Allow users to insert their own daily_zikr" ON public.daily_zikr FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Allow users to update their own daily_zikr" ON public.daily_zikr FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Allow public read access on wazifa_places" ON public.wazifa_places FOR SELECT USING (true);
CREATE POLICY "Allow authenticated users to insert wazifa_places" ON public.wazifa_places FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow users to update their own wazifa_places" ON public.wazifa_places FOR UPDATE USING (auth.uid() = created_by);

-- Create functions
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, display_name)
    VALUES (new.id, new.raw_user_meta_data->>'full_name');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE FUNCTION public.update_task_remaining_number()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE public.tasks
        SET remaining_number = remaining_number - NEW.number_completed
        WHERE id = NEW.task_id;
    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE public.tasks
        SET remaining_number = remaining_number + OLD.number_completed - NEW.number_completed
        WHERE id = NEW.task_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to set the current access code (to be used in API calls)
CREATE OR REPLACE FUNCTION set_current_access_code(code text)
RETURNS void AS $$
BEGIN
    PERFORM set_config('app.current_access_code', code, true);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to update weekly campaigns
CREATE OR REPLACE FUNCTION update_weekly_campaigns()
RETURNS void AS $$
DECLARE
    campaign_record RECORD;
BEGIN
    FOR campaign_record IN 
        SELECT * FROM campaigns 
        WHERE is_weekly = true AND end_date < CURRENT_DATE
    LOOP
        UPDATE campaigns
        SET 
            start_date = campaign_record.end_date + INTERVAL '1 day',
            end_date = campaign_record.end_date + INTERVAL '8 days'
        WHERE id = campaign_record.id;

        -- Reset task progress
        UPDATE tasks
        SET remaining_number = total_number
        WHERE campaign_id = campaign_record.id;
    END LOOP;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Create triggers
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

CREATE TRIGGER on_user_task_change
AFTER INSERT OR UPDATE ON public.user_tasks
FOR EACH ROW EXECUTE PROCEDURE public.update_task_remaining_number();

-- Create indexes
CREATE INDEX idx_campaigns_access_code ON public.campaigns(access_code);
CREATE INDEX idx_campaigns_is_weekly ON public.campaigns(is_weekly);
CREATE INDEX idx_user_tasks_user_id ON public.user_tasks(user_id);
CREATE INDEX idx_daily_zikr_user_id_date ON public.daily_zikr(user_id, date);
CREATE INDEX idx_wazifa_places_location ON public.wazifa_places USING GIST (
    ST_SetSRID(ST_MakePoint(longitude, latitude), 4326)
);

-- Enable PostGIS extension for geospatial functionality
CREATE EXTENSION IF NOT EXISTS postgis;

-- Create a cron job to run the update_weekly_campaigns function daily
CREATE EXTENSION IF NOT EXISTS pg_cron;
SELECT cron.schedule('0 0 * * *', $$SELECT update_weekly_campaigns()$$);

-- Insert some sample badges
INSERT INTO public.badges (name, description, image_url) VALUES
('10 Tasks Completed', 'Completed 10 Zikr tasks', 'https://example.com/badges/10_tasks.png'),
('50 Tasks Completed', 'Completed 50 Zikr tasks', 'https://example.com/badges/50_tasks.png'),
('7 Day Streak', 'Completed tasks for 7 consecutive days', 'https://example.com/badges/7_day_streak.png'),
('30 Day Streak', 'Completed tasks for 30 consecutive days', 'https://example.com/badges/30_day_streak.png');

