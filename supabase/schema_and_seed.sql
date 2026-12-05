-- ============================================================================
-- সরকারি সেবা সহায়ক (Govt Service Assistant) - Fresh Supabase Schema & Seed
-- Project ID: tmqmpqkbgwileouiglpi
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. SERVICES TABLE
CREATE TABLE IF NOT EXISTS public.services (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category TEXT NOT NULL DEFAULT 'identity',
    intent_label TEXT NOT NULL DEFAULT '',
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    required_documents TEXT[] NOT NULL DEFAULT '{}',
    government_fee TEXT NOT NULL,
    fee_warning TEXT NOT NULL DEFAULT 'সরকারি নির্ধারিত ফির বাইরে কোনো অতিরিক্ত টাকা বা স্পিড মানি দেবেন না।',
    processing_time TEXT NOT NULL,
    office_address TEXT NOT NULL,
    assistance_center TEXT NOT NULL DEFAULT 'নিজে আবেদন করতে না পারলে নিকটস্থ ইউনিয়ন ডিজিটাল সেন্টার (UDC) বা পৌর ডিজিটাল সেন্টারে যান অথবা ৩৩৩ নম্বরে কল করুন।',
    common_mistakes TEXT[] NOT NULL DEFAULT '{}',
    rejection_fixes JSONB NOT NULL DEFAULT '[]'::jsonb,
    icon_name TEXT NOT NULL DEFAULT 'description',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. SERVICE STEPS TABLE
CREATE TABLE IF NOT EXISTS public.service_steps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    service_id UUID NOT NULL REFERENCES public.services(id) ON DELETE CASCADE,
    step_order INT NOT NULL,
    step_title TEXT NOT NULL,
    step_description TEXT NOT NULL,
    UNIQUE(service_id, step_order)
);

-- 3. USER PROGRESS TABLE
CREATE TABLE IF NOT EXISTS public.user_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    service_id UUID NOT NULL REFERENCES public.services(id) ON DELETE CASCADE,
    tracking_number TEXT NOT NULL UNIQUE,
    current_step INT NOT NULL DEFAULT 1,
    total_steps INT NOT NULL DEFAULT 4,
    current_step_name TEXT NOT NULL,
    plain_explanation TEXT NOT NULL DEFAULT '',
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'additional_docs_required')),
    uploaded_doc_urls TEXT[] NOT NULL DEFAULT '{}',
    last_updated TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. USER NOTIFICATIONS TABLE (Realtime & FCM Push ট্রিগারের জন্য)
CREATE TABLE IF NOT EXISTS public.user_notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    notification_type TEXT NOT NULL CHECK (
        notification_type IN (
            'New Message',
            'Connection Request',
            'Connection Accepted',
            'New Interaction',
            'Online Activity',
            'Security Alert',
            'System Notification'
        )
    ),
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Realtime প্রকাশনা সক্রিয় করা (যদি publication বিদ্যমান থাকে)
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.user_progress;
        ALTER PUBLICATION supabase_realtime ADD TABLE public.user_notifications;
    END IF;
END
$$;

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================

ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.service_steps ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_notifications ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public can read services" ON public.services;
CREATE POLICY "Public can read services"
ON public.services FOR SELECT
TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Public can read service_steps" ON public.service_steps;
CREATE POLICY "Public can read service_steps"
ON public.service_steps FOR SELECT
TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Users can view own progress" ON public.user_progress;
CREATE POLICY "Users can view own progress"
ON public.user_progress FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own progress" ON public.user_progress;
CREATE POLICY "Users can insert own progress"
ON public.user_progress FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own progress" ON public.user_progress;
CREATE POLICY "Users can update own progress"
ON public.user_progress FOR UPDATE
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can view own notifications" ON public.user_notifications;
CREATE POLICY "Users can view own notifications"
ON public.user_notifications FOR SELECT
TO authenticated
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own notifications" ON public.user_notifications;
CREATE POLICY "Users can update own notifications"
ON public.user_notifications FOR UPDATE
TO authenticated
USING (auth.uid() = user_id);

-- ট্র্যাকিং নাম্বার দিয়ে পাবলিক স্ট্যাটাস সার্চ RPC
CREATE OR REPLACE FUNCTION public.get_progress_by_tracking(p_tracking_number TEXT)
RETURNS TABLE (
    tracking_number TEXT,
    service_name TEXT,
    current_step INT,
    total_steps INT,
    current_step_name TEXT,
    plain_explanation TEXT,
    status TEXT,
    last_updated TIMESTAMPTZ
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    RETURN QUERY
    SELECT 
        up.tracking_number,
        s.name AS service_name,
        up.current_step,
        up.total_steps,
        up.current_step_name,
        up.plain_explanation,
        up.status,
        up.last_updated
    FROM public.user_progress up
    JOIN public.services s ON up.service_id = s.id
    WHERE LOWER(TRIM(up.tracking_number)) = LOWER(TRIM(p_tracking_number));
END;
$$;

GRANT EXECUTE ON FUNCTION public.get_progress_by_tracking(TEXT) TO anon, authenticated;

-- ============================================================================
-- SEED DATA (জন্ম নিবন্ধন, এনআইডি সংশোধন, ই-পাসপোর্ট, ভূমি নামজারি, ভাতা)
-- ============================================================================

INSERT INTO public.services (
    id, category, intent_label, name, description, required_documents,
    government_fee, fee_warning, processing_time, office_address,
    assistance_center, common_mistakes, rejection_fixes, icon_name
)
VALUES
(
    '11111111-1111-1111-1111-111111111111',
    'identity',
    'নতুন জন্ম নিবন্ধন করতে চাই',
    'নতুন জন্ম নিবন্ধন সনদ',
    'শিশু বা যেকোনো বয়সের নাগরিকের নতুন জন্ম নিবন্ধন সনদের আবেদন ও সনদ সংগ্রহের সহজ নিয়ম।',
    ARRAY[
        'ইপিআই (টিকা) কার্ড বা হাসপাতালের জন্ম সনদ',
        'পিতা ও মাতার অনলাইন জন্ম নিবন্ধন সনদের কপি',
        'পিতা ও মাতার জাতীয় পরিচয়পত্রের (NID) ফটোকপি',
        'হোল্ডিং ট্যাক্স পরিশোধের রশিদ',
        'সচল মোবাইল নম্বর'
    ],
    '০-৪৫ দিন: ফ্রি | ৪৫ দিন-৫ বছর: ২৫ টাকা | ৫ বছরের বেশি: ৫০ টাকা',
    'সরকারি ফি সর্বোচ্চ ৫০ টাকা। জরুরি করে দেওয়ার নামে কেউ ৫০০ বা ১,২০০ টাকা চাইলে দেবেন না—এটি অনানুষ্ঠানিক টাকা।',
    '৭ থেকে ১৫ কার্যদিবস',
    'নিকটস্থ ইউনিয়ন পরিষদ কার্যালয়, পৌরসভা বা সিটি কর্পোরেশন আঞ্চলিক অফিস (bdris.gov.bd)',
    'নিজে অনলাইনে ফরম পূরণ করতে না পারলে নিকটস্থ ইউনিয়ন ডিজিটাল সেন্টার (UDC) বা পৌর ডিজিটাল সেন্টারে যান। সহায়তার জন্য ৩৩৩ নম্বরে কল করুন।',
    ARRAY[
        'পিতা-মাতার অনলাইন জন্ম নিবন্ধন না করেই সন্তানের আবেদন করা',
        'ইংরেজি ও বাংলা বানানে পিতা-মাতার নামের অমিল রাখা',
        'আবেদনের প্রিন্ট কপি ১৫ দিনের মধ্যে অফিসে জমা না দেওয়া'
    ],
    '[
        {"reason": "পিতা-মাতার জন্ম নিবন্ধন অনলাইনে পাওয়া যাচ্ছে না", "fix": "আগে পিতা-মাতার ১৭ ডিজিটের অনলাইন জন্ম নিবন্ধন যাচাই বা নতুন করে নিবন্ধন করে নিন।"},
        {"reason": "নামের বানান বা জন্মতারিখ অমিল", "fix": "ভয় পাবেন না—টিকা কার্ড বা স্কুল সনদ নিয়ে ইউনিয়ন পরিষদ সচিবের মাধ্যমে তথ্য সংশোধন আবেদন করুন।"}
    ]'::jsonb,
    'child_care'
),
(
    '22222222-2222-2222-2222-222222222222',
    'identity',
    'ভোটার আইডি (NID) কার্ডের ভুল ঠিক করতে চাই',
    'জাতীয় পরিচয়পত্র (NID) তথ্য সংশোধন',
    'ভোটার আইডি কার্ডের নিজের নাম, পিতা-মাতার নাম, জন্ম তারিখ বা ঠিকানা ভুল থাকলে তা সংশোধনের সহজ প্রক্রিয়া।',
    ARRAY[
        'এসএসসি বা সমমানের পরীক্ষার সনদপত্র (শিক্ষাগত যোগ্যতা থাকলে)',
        'অনলাইন জন্ম নিবন্ধন সনদের কপি',
        'পিতা-মাতার এনআইডি কার্ডের ফটোকপি',
        'পাসপোর্ট বা ড্রাইভিং লাইসেন্স (যদি থাকে)',
        'সংশোধন ফি জমার রশিদ (বিকাশ/রকেট/সোনালী ব্যাংক)'
    ],
    'সাধারণ তথ্য সংশোধন: ২৩০ টাকা (ভ্যাটসহ) | জরুরি: ৩৪৫ টাকা',
    'সরকারি ফি মাত্র ২৩০ টাকা। কোনো মধ্যস্বত্বভোগীকে হাজার হাজার টাকা দেবেন না; অনলাইনে বা নির্বাচন অফিসে নিজেই আবেদন করা যায়।',
    '১৫ থেকে ৩০ কার্যদিবস',
    'উপজেলা বা থানা নির্বাচন অফিস এবং অনলাইনে services.nidw.gov.bd',
    'নিজে করতে না পারলে নিকটস্থ ডিজিটাল সেন্টার বা সরাসরি উপজেলা নির্বাচন অফিসের হেল্পডেস্কে যান। অথবা ১০৫ / ৩৩৩ নম্বরে কল করুন।',
    ARRAY[
        'ফি জমা দেওয়ার পর আবেদন সাবমিট না করে বের হয়ে আসা',
        'মূল সনদের স্ক্যান কপি ঝাপসা বা অস্পষ্টভাবে আপলোড করা',
        'দালালের হাতে মূল কাগজপত্র বা টাকা তুলে দেওয়া'
    ],
    '[
        {"reason": "আপলোড করা কাগজ অস্পষ্ট বা অসম্পূর্ণ", "fix": "আবেদন বাতিল হয়নি—মূল সনদের পরিষ্কার ছবি তুলে আবার আপলোড করুন।"},
        {"reason": "জন্মতারিখ বেশি ব্যবধানে পরিবর্তনের আবেদন", "fix": "এসএসসি সনদ ও জন্ম নিবন্ধনসহ সরাসরি উপজেলা নির্বাচন কর্মকর্তার সাথে সাক্ষাৎ করুন।"}
    ]'::jsonb,
    'badge'
),
(
    '33333333-3333-3333-3333-333333333333',
    'identity',
    'নতুন ই-পাসপোর্ট বা নবায়ন করতে চাই',
    'ই-পাসপোর্ট আবেদন ও নবায়ন',
    'নতুন ই-পাসপোর্ট তৈরি বা মেয়াদোত্তীর্ণ পাসপোর্ট নবায়নের সরকারি ফি ও ধাপসমূহ।',
    ARRAY[
        'জাতীয় পরিচয়পত্র (NID) বা অনলাইন জন্ম নিবন্ধন সনদ',
        'অনলাইন আবেদন সারাংশ (Application Summary) প্রিন্ট কপি',
        'ব্যাংক চালান বা অনলাইন পেমেন্ট স্লিপ',
        'পুরাতন পাসপোর্ট (নবায়নের ক্ষেত্রে)'
    ],
    '৪৮ পৃষ্ঠা (৫ বছর): ৪,০২৫ টাকা | ৪৮ পৃষ্ঠা (১০ বছর): ৫,৭৫০ টাকা (ভ্যাটসহ)',
    'ব্যাংক বা অনলাইন পেমেন্টের বাইরে আঞ্চলিক পাসপোর্ট অফিসে কোনো অতিরিক্ত ফি লাগে না। দালাল থেকে দূরে থাকুন।',
    'সাধারণ: ১৫-২১ কার্যদিবস | জরুরি: ৭-১০ কার্যদিবস',
    'আঞ্চলিক পাসপোর্ট অফিস এবং অনলাইনে epassport.gov.bd',
    'অনলাইনে আবেদন ফরম পূরণে অসুবিধা হলে ইউনিয়ন বা পৌর ডিজিটাল সেন্টারে নির্ধারিত সামান্য সার্ভিস চার্জে ফরম পূরণ করে নিতে পারেন। হেল্পলাইন: ১৬৪৪৫।',
    ARRAY[
        'এনআইডি কার্ডের নামের বানানের সাথে পাসপোর্ট ফরমের বানান অমিল রাখা',
        'স্থায়ী ও বর্তমান ঠিকানা ভুল দেওয়া'
    ],
    '[
        {"reason": "এনআইডি তথ্যের সাথে অমিল", "fix": "আগে এনআইডি তথ্য সংশোধন করুন অথবা এনআইডি অনুযায়ী পাসপোর্ট ফরম পূরণ করুন।"}
    ]'::jsonb,
    'flight_takeoff'
),
(
    '44444444-4444-4444-4444-444444444444',
    'land_business',
    'জমির নামজারি (মিউটেশন) করতে চাই',
    'ই-নামজারি (জমি মিউটেশন)',
    'জমি কেনা বা উত্তরাধিকার সূত্রে প্রাপ্ত জমির মালিকানা রেকর্ড হালনাগাদ করার অনলাইন প্রক্রিয়া।',
    ARRAY[
        'সর্বশেষ খতিয়ান (CS/SA/RS/BS) এর কপি',
        'দলিলের ফটোকপি বা ওয়ারিশ সনদ',
        'হালনাগাদ ভূমি উন্নয়ন কর (খাজনা) পরিশোধের রশিদ',
        'আবেদনকারীর জাতীয় পরিচয়পত্র (NID) ও ছবি'
    ],
    'আবেদন ফি: ৭০ টাকা + ডিসিআর (DCR) ফি: ১,১০০ টাকা = মোট ১,১৭০ টাকা',
    'সরকারি মোট খরচ মাত্র ১,১৭০ টাকা। জমির নামজারির জন্য কেউ ২৫,০০০ থেকে ৫০,০০০ টাকা চাইলে দেবেন না—পুরো প্রক্রিয়াটি অনলাইনে ও স্বচ্ছ।',
    '২৮ কার্যদিবস',
    'উপজেলা সহকারী কমিশনার (ভূমি) / AC Land অফিস এবং mutation.land.gov.bd',
    'আবেদন করতে সহায়তার জন্য ইউনিয়ন ভূমি অফিস, ডিজিটাল সেন্টার অথবা ভূমি সেবা হটলাইন ১৬১২২ নম্বরে কল করুন।',
    ARRAY[
        'খাজনা বকেয়া রেখে নামজারির আবেদন করা',
        'দাগের নম্বর বা জমির পরিমাণ ভুল লেখা'
    ],
    '[
        {"reason": "খাজনা বকেয়া রয়েছে", "fix": "ldtax.gov.bd থেকে অনলাইনে বকেয়া ভূমি উন্নয়ন কর পরিশোধ করে রশিদ যুক্ত করুন।"}
    ]'::jsonb,
    'landscape'
),
(
    '55555555-5555-5555-5555-555555555555',
    'allowance',
    'বয়স্ক বা বিধবা ভাতার আবেদন করতে চাই',
    'সামাজিক নিরাপত্তা ভাতা (বয়স্ক/বিধবা/প্রতিবন্ধী)',
    'প্রবীণ নাগরিক, বিধবা ও প্রতিবন্ধী ব্যক্তিদের সরকারি মাসিক ভাতার জন্য অনলাইন আবেদন।',
    ARRAY[
        'জাতীয় পরিচয়পত্র (NID) (বয়স্ক ভাতার ক্ষেত্রে পুরুষ ৬৫+, নারী ৬২+ বছর)',
        'নিজের নামে নিবন্ধিত সচল মোবাইল নম্বর (বিকাশ/নগদ অ্যাকাউন্টসহ)',
        'স্বামীর মৃত্যু সনদ (বিধবা ভাতার ক্ষেত্রে)',
        'সুবর্ণ নাগরিক কার্ড (প্রতিবন্ধী ভাতার ক্ষেত্রে)'
    ],
    'সম্পূর্ণ বিনামূল্যে (০ টাকা)',
    'ভাতা কার্ড করে দেওয়ার জন্য কাউকে এক টাকাও দেবেন না। এটি সম্পূর্ণ বিনামূল্যে সরকার প্রদান করে।',
    'যাচাই-বাছাই সাপেক্ষে ৩০ থেকে ৪৫ দিন',
    'উপজেলা সমাজসেবা কার্যালয় এবং mis.bhata.gov.bd',
    'নিকটস্থ ইউনিয়ন ডিজিটাল সেন্টার বা সরাসরি উপজেলা সমাজসেবা অফিসে গিয়ে বিনামূল্যে সহায়তা নিন। হেল্পলাইন: ১০৯৮ বা ৩৩৩।',
    ARRAY[
        'অন্যের মোবাইল নম্বর বা সিম ব্যবহার করা'
    ],
    '[
        {"reason": "মোবাইল ব্যাংকিং নম্বর এনআইডির সাথে মিলছে না", "fix": "নিজের এনআইডি দিয়ে নিবন্ধিত সিম কার্ডে বিকাশ বা নগদ অ্যাকাউন্ট খুলে সমাজসেবা অফিসে আপডেট করুন।"}
    ]'::jsonb,
    'elderly'
);

INSERT INTO public.service_steps (service_id, step_order, step_title, step_description)
VALUES
('11111111-1111-1111-1111-111111111111', 1, 'কাগজপত্র সংগ্রহ করুন', 'হাসপাতালের ছাড়পত্র বা টিকা কার্ড এবং পিতা-মাতার এনআইডি ও অনলাইন জন্ম সনদ একত্র করুন।'),
('11111111-1111-1111-1111-111111111111', 2, 'অনলাইনে আবেদন ফরম পূরণ', 'bdris.gov.bd ওয়েবসাইটে গিয়ে সঠিক বাংলা ও ইংরেজি বানানে ফরম পূরণ করে প্রিন্ট নিন।'),
('11111111-1111-1111-1111-111111111111', 3, 'অফিসে কাগজপত্র ও ফি জমা', 'প্রিন্ট কপি ও প্রয়োজনীয় কাগজপত্রসহ ইউনিয়ন পরিষদ বা পৌরসভা অফিসে জমা দিয়ে রশিদ নিন।'),
('22222222-2222-2222-2222-222222222222', 1, 'অনলাইনে অ্যাকাউন্ট রেজিস্ট্রেশন', 'services.nidw.gov.bd পোর্টালে এনআইডি নম্বর ও জন্ম তারিখ দিয়ে অ্যাকাউন্ট খুলুন।'),
('22222222-2222-2222-2222-222222222222', 2, 'নির্ধারিত ফি পরিশোধ', 'বিকাশ, রকেট বা সোনালী ব্যাংকের মাধ্যমে নির্ধারিত ২৩০ টাকা ফি জমা দিন।'),
('22222222-2222-2222-2222-222222222222', 3, 'তথ্য পরিবর্তন ও কাগজ আপলোড', 'সঠিক তথ্য লিখে প্রয়োজনীয় মূল সনদের স্পষ্ট ছবি আপলোড করে সাবমিট করুন।'),
('33333333-3333-3333-3333-333333333333', 1, 'অনলাইনে ফরম পূরণ', 'epassport.gov.bd ওয়েবসাইটে এনআইডি অনুযায়ী তথ্য দিয়ে আবেদন ফরম পূরণ করুন।'),
('33333333-3333-3333-3333-333333333333', 2, 'পাসপোর্ট ফি পরিশোধ ও বায়োমেট্রিক', 'ব্যাংকে ফি জমা দিয়ে নির্ধারিত তারিখে পাসপোর্ট অফিসে ছবি ও আঙুলের ছাপ দিন।'),
('44444444-4444-4444-4444-444444444444', 1, 'অনলাইনে আবেদন ও ৭০ টাকা ফি', 'mutation.land.gov.bd ওয়েবসাইটে জমির তথ্য ও কাগজ স্ক্যান করে ৭০ টাকা ফি দিন।'),
('44444444-4444-4444-4444-444444444444', 2, 'শুনানি ও ১,১০০ টাকা ডিসিআর ফি', 'মূল দলিল দেখানোর পর আবেদন মঞ্জুর হলে ১,১০০ টাকা ফি দিয়ে খতিয়ান ডাউনলোড করুন।'),
('55555555-5555-5555-5555-555555555555', 1, 'অনলাইন আবেদন জমা', 'mis.bhata.gov.bd ওয়েবসাইটে বা ডিজিটাল সেন্টারে গিয়ে এনআইডি ও মোবাইল নম্বর দিয়ে আবেদন করুন।'),
('55555555-5555-5555-5555-555555555555', 2, 'মোবাইলে সরাসরি ভাতা গ্রহণ', 'অনুমোদন হলে সরাসরি আপনার বিকাশ বা নগদ নম্বরে ভাতার টাকা চলে আসবে।');

INSERT INTO public.user_progress (service_id, tracking_number, current_step, total_steps, current_step_name, plain_explanation, status)
VALUES
('11111111-1111-1111-1111-111111111111', 'BDR-2026-1001', 3, 4, 'অফিসে কাগজপত্র যাচাই চলছে', 'কর্মকর্তা আপনার জমা দেওয়া কাগজপত্র মিলিয়ে দেখছেন। সাধারণত ৩ থেকে ৫ দিন সময় লাগে, দুশ্চিন্তার কিছু নেই।', 'pending'),
('22222222-2222-2222-2222-222222222222', 'NID-2026-5050', 4, 4, 'সংশোধন অনুমোদিত হয়েছে', 'আপনার এনআইডি সংশোধন সফলভাবে অনুমোদন হয়েছে। এখন আপনি অনলাইন থেকে নতুন কার্ড ডাউনলোড করতে পারবেন।', 'approved'),
('22222222-2222-2222-2222-222222222222', 'NID-2026-9999', 2, 4, 'অতিরিক্ত কাগজপত্র প্রয়োজন', 'আপনার আবেদন বাতিল হয়নি। শুধু এসএসসি সনদ বা জন্ম নিবন্ধনের আরও পরিষ্কার ছবি পুনরায় জমা দিতে হবে।', 'additional_docs_required');
