-- Add new columns to the campaigns table
ALTER TABLE public.campaigns
ADD COLUMN is_public BOOLEAN DEFAULT true,
ADD COLUMN access_code TEXT,
ADD COLUMN is_weekly BOOLEAN DEFAULT false;

-- Create an index on the access_code for faster lookups
CREATE INDEX idx_campaigns_access_code ON public.campaigns(access_code);

-- Update the RLS policies for campaigns
CREATE POLICY "Allow users to read public campaigns" 
ON public.campaigns FOR SELECT 
USING (is_public = true OR auth.uid() = created_by);

CREATE POLICY "Allow users to read private campaigns with access code" 
ON public.campaigns FOR SELECT 
USING (
  is_public = false AND 
  (auth.uid() = created_by OR access_code = current_setting('app.current_access_code', true))
);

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

-- Create a cron job to run the update_weekly_campaigns function daily
SELECT cron.schedule('0 0 * * *', $$SELECT update_weekly_campaigns()$$);

