-- Create Silsilas table
CREATE TABLE silsilas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    owner_id UUID REFERENCES auth.users(id) ON DELETE CASCADE DEFAULT auth.uid(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create Silsila Lineage table
CREATE TABLE silsila_lineage (
    silsila_id UUID REFERENCES silsilas(id) ON DELETE CASCADE,
    teacher_id UUID REFERENCES auth.users(id) ON DELETE CASCADE, -- Assuming auth.users is the user table
    student_id UUID REFERENCES auth.users(id) ON DELETE CASCADE, -- Assuming auth.users is the user table
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (silsila_id, teacher_id, student_id)
);

-- Enable Row Level Security (RLS) for silsilas table
ALTER TABLE silsilas ENABLE ROW LEVEL SECURITY;

-- Policy for silsilas: authenticated users can read silsilas they are part of (either as owner, teacher or student)
CREATE POLICY "Users can view silsilas they are part of" ON silsilas
FOR SELECT USING (
    owner_id = auth.uid() OR
    EXISTS (SELECT 1 FROM silsila_lineage WHERE silsila_id = silsilas.id AND (teacher_id = auth.uid() OR student_id = auth.uid()))
);

-- Policy for silsilas: authenticated users can create silsilas
CREATE POLICY "Authenticated users can create silsilas" ON silsilas
FOR INSERT WITH CHECK (auth.uid() = owner_id);

-- Policy for silsilas: authenticated users can update silsilas they own
CREATE POLICY "Owners can update silsilas" ON silsilas
FOR UPDATE USING (auth.uid() = owner_id);

-- Policy for silsilas: authenticated users can delete silsilas they own
CREATE POLICY "Owners can delete silsilas" ON silsilas
FOR DELETE USING (auth.uid() = owner_id);


-- Enable Row Level Security (RLS) for silsila_lineage table
ALTER TABLE silsila_lineage ENABLE ROW LEVEL SECURITY;

-- Policy for silsila_lineage: authenticated users can read lineage they are part of
CREATE POLICY "Users can view silsila lineage they are part of" ON silsila_lineage
FOR SELECT USING (
    EXISTS (SELECT 1 FROM silsilas WHERE id = silsila_id AND owner_id = auth.uid()) OR
    teacher_id = auth.uid() OR
    student_id = auth.uid()
);

-- Policy for silsila_lineage: authenticated users can insert into lineage if they are the owner of the silsila, or the teacher, or the student
CREATE POLICY "Authenticated users can insert silsila lineage" ON silsila_lineage
FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM silsilas WHERE id = silsila_id AND owner_id = auth.uid()) OR
    teacher_id = auth.uid() OR
    student_id = auth.uid()
);

-- Policy for silsila_lineage: authenticated users can delete lineage they created or are involved in
CREATE POLICY "Authenticated users can delete silsila lineage" ON silsila_lineage
FOR DELETE USING (
    EXISTS (SELECT 1 FROM silsilas WHERE id = silsila_id AND owner_id = auth.uid()) OR
    teacher_id = auth.uid() OR
    student_id = auth.uid()
);