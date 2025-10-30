-- Create user_campaigns table
CREATE TABLE public.user_campaigns (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users NOT NULL, -- Assuming auth.users for main user ID
    campaign_id UUID REFERENCES public.campaigns NOT NULL,
    joined_date TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, campaign_id)
);

-- Create user_campaign_tasks table
CREATE TABLE public.user_campaign_tasks (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users NOT NULL, -- Assuming auth.users for main user ID
    campaign_id UUID REFERENCES public.campaigns NOT NULL,
    task_id UUID REFERENCES public.tasks NOT NULL,
    subscribed_quantity INTEGER NOT NULL,
    completed_quantity INTEGER DEFAULT 0,
    joined_date TIMESTAMPTZ DEFAULT NOW(),
    is_completed BOOLEAN DEFAULT FALSE
);

-- Enable Row Level Security (RLS) for new tables
ALTER TABLE public.user_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_campaign_tasks ENABLE ROW LEVEL SECURITY;

-- Create policies for user_campaigns
CREATE POLICY "Users can view their own campaign registrations"
ON public.user_campaigns FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can register themselves to campaigns"
ON public.user_campaigns FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own campaign registrations"
ON public.user_campaigns FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own campaign registrations"
ON public.user_campaigns FOR DELETE
USING (auth.uid() = user_id);


-- Create policies for user_campaign_tasks
CREATE POLICY "Users can view their own task subscriptions"
ON public.user_campaign_tasks FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can subscribe to tasks"
ON public.user_campaign_tasks FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own task subscriptions"
ON public.user_campaign_tasks FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own task subscriptions"
ON public.user_campaign_tasks FOR DELETE
USING (auth.uid() = user_id);
