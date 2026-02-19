-- AgriCredit Supabase Schema
-- Run this in Supabase SQL Editor

-- 1. Profiles table (extends auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT '',
  phone TEXT,
  dob TEXT,
  address TEXT,
  district TEXT,
  state TEXT,
  village TEXT,
  landholding_acres REAL DEFAULT 0,
  irrigation_type TEXT,
  years_farming INT DEFAULT 0,
  aadhaar_hash TEXT,
  kisan_id TEXT,
  kyc_verified BOOLEAN DEFAULT FALSE,
  photo_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Farms table
CREATE TABLE IF NOT EXISTS public.farms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  acres REAL NOT NULL DEFAULT 0,
  latitude REAL,
  longitude REAL,
  irrigation_type TEXT,
  soil_type TEXT,
  status TEXT DEFAULT 'Active', -- Active, Fallow, Harvested
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Crops table (crop cycles per farm)
CREATE TABLE IF NOT EXISTS public.crops (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  farm_id UUID NOT NULL REFERENCES public.farms(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  crop_name TEXT NOT NULL,
  season TEXT, -- Kharif, Rabi, Zaid
  sowing_date DATE,
  expected_harvest DATE,
  actual_harvest DATE,
  irrigation_type TEXT,
  estimated_yield REAL,
  actual_yield REAL,
  is_current BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Trust Scores table
CREATE TABLE IF NOT EXISTS public.trust_scores (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  total_score INT NOT NULL DEFAULT 500,
  yield_stability INT DEFAULT 150,
  crop_health INT DEFAULT 100,
  weather_resilience INT DEFAULT 100,
  financial_behavior INT DEFAULT 100,
  repayment_history INT DEFAULT 50,
  risk_category TEXT DEFAULT 'Medium',
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Loans table
CREATE TABLE IF NOT EXISTS public.loans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  amount REAL NOT NULL,
  tenure_months INT NOT NULL,
  interest_rate REAL DEFAULT 9.5,
  emi REAL,
  status TEXT DEFAULT 'Under Review', -- Under Review, Approved, Rejected, Disbursed
  applied_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Enable Row Level Security
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.farms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.crops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trust_scores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loans ENABLE ROW LEVEL SECURITY;

-- 7. RLS Policies: Users can only access their own data
CREATE POLICY "Users can view own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON public.profiles FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can view own farms" ON public.farms FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own farms" ON public.farms FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own farms" ON public.farms FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own farms" ON public.farms FOR DELETE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own crops" ON public.crops FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own crops" ON public.crops FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own crops" ON public.crops FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own trust_scores" ON public.trust_scores FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own trust_scores" ON public.trust_scores FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own trust_scores" ON public.trust_scores FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own loans" ON public.loans FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own loans" ON public.loans FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own loans" ON public.loans FOR UPDATE USING (auth.uid() = user_id);

-- 8. Auto-create profile on signup (trigger function)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'name', ''));

  INSERT INTO public.trust_scores (user_id, total_score)
  VALUES (NEW.id, 500);

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
