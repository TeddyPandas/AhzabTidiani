-- Create silsila table
CREATE TABLE public.silsila (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES public.profiles NOT NULL,
    teacher_id UUID REFERENCES public.profiles NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, teacher_id)
);

-- Set up Row Level Security (RLS)
ALTER TABLE public.silsila ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Allow users to read their own silsila" ON public.silsila FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Allow users to insert their own silsila" ON public.silsila FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Allow users to delete their own silsila" ON public.silsila FOR DELETE USING (auth.uid() = user_id);

-- Create indexes
CREATE INDEX idx_silsila_user_id ON public.silsila(user_id);
CREATE INDEX idx_silsila_teacher_id ON public.silsila(teacher_id);
