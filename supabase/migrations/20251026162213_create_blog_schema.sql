/*
  # Health & Wellness Blog Database Schema

  ## Overview
  Creates the core database structure for a health and wellness blog platform with categories, posts, and newsletter functionality.

  ## 1. New Tables
  
  ### `categories`
  - `id` (uuid, primary key) - Unique identifier for each category
  - `name` (text, unique) - Category name (e.g., "Nutrition", "Fitness", "Mental Health")
  - `slug` (text, unique) - URL-friendly version of the name
  - `description` (text) - Brief description of the category
  - `created_at` (timestamptz) - Timestamp of category creation
  
  ### `posts`
  - `id` (uuid, primary key) - Unique identifier for each blog post
  - `title` (text) - Post title
  - `slug` (text, unique) - URL-friendly version of the title
  - `excerpt` (text) - Short summary of the post
  - `content` (text) - Full post content
  - `image_url` (text) - Featured image URL
  - `category_id` (uuid, foreign key) - Reference to categories table
  - `author` (text) - Author name
  - `reading_time` (integer) - Estimated reading time in minutes
  - `published` (boolean) - Whether the post is published
  - `created_at` (timestamptz) - Timestamp of post creation
  - `updated_at` (timestamptz) - Timestamp of last update
  
  ### `newsletter_subscribers`
  - `id` (uuid, primary key) - Unique identifier for each subscriber
  - `email` (text, unique) - Subscriber email address
  - `subscribed_at` (timestamptz) - Timestamp of subscription
  - `active` (boolean) - Whether subscription is active

  ## 2. Security
  - Enable Row Level Security (RLS) on all tables
  - Public read access for published posts and categories
  - Public insert access for newsletter subscriptions
  - Restrict write access for posts and categories (admin only in future)

  ## 3. Important Notes
  - All tables use UUIDs for primary keys
  - Timestamps use timestamptz for timezone awareness
  - Unique constraints on slugs prevent duplicate URLs
  - Foreign key ensures referential integrity between posts and categories
*/

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text UNIQUE NOT NULL,
  slug text UNIQUE NOT NULL,
  description text DEFAULT '',
  created_at timestamptz DEFAULT now()
);

-- Create posts table
CREATE TABLE IF NOT EXISTS posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  slug text UNIQUE NOT NULL,
  excerpt text DEFAULT '',
  content text NOT NULL,
  image_url text DEFAULT '',
  category_id uuid REFERENCES categories(id) ON DELETE SET NULL,
  author text DEFAULT 'Wellness Team',
  reading_time integer DEFAULT 5,
  published boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create newsletter_subscribers table
CREATE TABLE IF NOT EXISTS newsletter_subscribers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text UNIQUE NOT NULL,
  subscribed_at timestamptz DEFAULT now(),
  active boolean DEFAULT true
);

-- Enable Row Level Security
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE newsletter_subscribers ENABLE ROW LEVEL SECURITY;

-- Categories policies: Public read access
CREATE POLICY "Anyone can view categories"
  ON categories
  FOR SELECT
  TO public
  USING (true);

-- Posts policies: Public can read published posts
CREATE POLICY "Anyone can view published posts"
  ON posts
  FOR SELECT
  TO public
  USING (published = true);

-- Newsletter policies: Public can subscribe
CREATE POLICY "Anyone can subscribe to newsletter"
  ON newsletter_subscribers
  FOR INSERT
  TO public
  WITH CHECK (true);

-- Newsletter policies: Public can read their own subscription
CREATE POLICY "Anyone can view subscriptions"
  ON newsletter_subscribers
  FOR SELECT
  TO public
  USING (true);

-- Create index for better query performance
CREATE INDEX IF NOT EXISTS idx_posts_category_id ON posts(category_id);
CREATE INDEX IF NOT EXISTS idx_posts_published ON posts(published);
CREATE INDEX IF NOT EXISTS idx_posts_created_at ON posts(created_at DESC);

-- Insert default categories
INSERT INTO categories (name, slug, description) VALUES
  ('Nutrition', 'nutrition', 'Healthy eating tips, recipes, and nutritional guidance'),
  ('Fitness', 'fitness', 'Workout routines, exercise tips, and fitness advice'),
  ('Mental Health', 'mental-health', 'Mindfulness, stress management, and emotional wellness'),
  ('Yoga & Meditation', 'yoga-meditation', 'Yoga practices, meditation techniques, and spiritual wellness'),
  ('Sleep & Recovery', 'sleep-recovery', 'Better sleep habits and recovery strategies'),
  ('Lifestyle', 'lifestyle', 'Holistic wellness and healthy lifestyle choices')
ON CONFLICT (slug) DO NOTHING;

-- Insert sample blog posts
INSERT INTO posts (title, slug, excerpt, content, image_url, category_id, author, reading_time, published) VALUES
  (
    '10 Superfoods to Boost Your Energy Naturally',
    '10-superfoods-boost-energy',
    'Discover the power of nutrient-dense foods that can transform your energy levels throughout the day.',
    E'# 10 Superfoods to Boost Your Energy Naturally\n\nFeeling tired and sluggish? The solution might be on your plate. These ten superfoods are packed with vitamins, minerals, and antioxidants that provide sustained energy without the crash.\n\n## 1. Quinoa\nThis complete protein contains all nine essential amino acids and is rich in complex carbohydrates for lasting energy.\n\n## 2. Spinach\nLoaded with iron and magnesium, spinach helps transport oxygen throughout your body, fighting fatigue naturally.\n\n## 3. Chia Seeds\nThese tiny powerhouses are packed with omega-3s, fiber, and protein, providing stable blood sugar and sustained energy.\n\n## 4. Bananas\nNature''s energy bar! Rich in potassium and natural sugars, bananas offer quick energy and help prevent muscle fatigue.\n\n## 5. Almonds\nA handful of almonds provides healthy fats, protein, and magnesium to keep you energized throughout the day.\n\n## 6. Sweet Potatoes\nComplex carbohydrates combined with fiber make sweet potatoes an excellent source of sustained energy.\n\n## 7. Green Tea\nThe combination of caffeine and L-theanine provides alert calmness and steady energy without jitters.\n\n## 8. Blueberries\nAntioxidants and natural sugars work together to boost brain function and provide gentle energy.\n\n## 9. Salmon\nOmega-3 fatty acids and B vitamins support energy production at the cellular level.\n\n## 10. Oats\nBeta-glucan fiber in oats slows digestion, providing steady energy release throughout your morning.\n\n## Making It Work\n\nIncorporate these foods into your daily routine gradually. Start your day with oatmeal topped with berries and almonds, enjoy a quinoa bowl for lunch with spinach and salmon, and snack on bananas with chia seed pudding.\n\nRemember, sustainable energy comes from whole foods, not quick fixes. Give your body the nutrients it needs, and watch your energy soar!',
    'https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg',
    (SELECT id FROM categories WHERE slug = 'nutrition'),
    'Dr. Sarah Mitchell',
    6,
    true
  ),
  (
    'Beginner''s Guide to Home Workouts: No Equipment Needed',
    'beginners-guide-home-workouts',
    'Start your fitness journey from home with these simple, effective exercises that require zero equipment.',
    E'# Beginner''s Guide to Home Workouts: No Equipment Needed\n\nYou don''t need a gym membership or fancy equipment to get fit. Your body is the best piece of workout equipment you own! This guide will help you start a sustainable fitness routine from the comfort of your home.\n\n## Getting Started\n\nBefore diving into exercises, remember these key principles:\n- Start slow and focus on form\n- Listen to your body\n- Consistency beats intensity\n- Warm up before and cool down after\n\n## The Essential Home Workout\n\n### Warm-Up (5 minutes)\n- Arm circles: 30 seconds each direction\n- Leg swings: 30 seconds each leg\n- Jumping jacks: 1 minute\n- High knees: 1 minute\n- Bodyweight squats: 2 minutes\n\n### Main Workout (20 minutes)\n\n**Circuit 1: Lower Body**\n- Squats: 15 reps\n- Lunges: 10 reps each leg\n- Glute bridges: 15 reps\n- Wall sit: 30 seconds\n\n**Circuit 2: Upper Body**\n- Push-ups (modified if needed): 10 reps\n- Tricep dips using a chair: 12 reps\n- Plank: 30 seconds\n- Superman holds: 15 reps\n\n**Circuit 3: Core**\n- Crunches: 20 reps\n- Bicycle crunches: 20 reps\n- Leg raises: 15 reps\n- Side plank: 20 seconds each side\n\nRepeat this circuit 2-3 times with 1-minute rest between circuits.\n\n### Cool Down (5 minutes)\n- Hamstring stretch\n- Quad stretch\n- Shoulder stretch\n- Cat-cow stretch\n- Child''s pose\n\n## Tips for Success\n\n1. **Schedule Your Workouts**: Treat them like important appointments\n2. **Track Progress**: Keep a simple log of your workouts\n3. **Stay Hydrated**: Drink water before, during, and after\n4. **Rest Days Matter**: Take at least 2 rest days per week\n5. **Modify When Needed**: It''s okay to adjust exercises to your fitness level\n\n## Creating Your Space\n\nYou need minimal space—just enough to lie down with arms extended. A yoga mat adds comfort but isn''t essential. Play energizing music and ensure good ventilation.\n\n## Moving Forward\n\nAs you build strength, increase repetitions or add more circuits. The key is consistency. Commit to 3-4 sessions per week, and you''ll see results within a month!\n\nRemember: Every fitness expert started as a beginner. Your journey starts with one workout.',
    'https://images.pexels.com/photos/4162449/pexels-photo-4162449.jpeg',
    (SELECT id FROM categories WHERE slug = 'fitness'),
    'Coach Mike Rodriguez',
    7,
    true
  ),
  (
    '5 Mindfulness Techniques to Reduce Daily Stress',
    '5-mindfulness-techniques-reduce-stress',
    'Simple yet powerful mindfulness practices you can use anywhere to calm your mind and reduce stress.',
    E'# 5 Mindfulness Techniques to Reduce Daily Stress\n\nIn our fast-paced world, stress seems unavoidable. But mindfulness offers a powerful antidote. These five techniques can help you find calm in chaos, no matter where you are.\n\n## What is Mindfulness?\n\nMindfulness is the practice of being present in the moment without judgment. It''s about observing your thoughts and feelings without getting caught up in them.\n\n## Technique 1: The 5-4-3-2-1 Grounding Method\n\nThis technique helps anchor you to the present moment:\n- **5 things** you can see\n- **4 things** you can touch\n- **3 things** you can hear\n- **2 things** you can smell\n- **1 thing** you can taste\n\nUse this when anxiety strikes or your mind races. It immediately brings you back to now.\n\n## Technique 2: Box Breathing\n\nA Navy SEAL technique that calms the nervous system:\n1. Inhale for 4 counts\n2. Hold for 4 counts\n3. Exhale for 4 counts\n4. Hold for 4 counts\n5. Repeat 4 times\n\nPerfect for high-stress moments like before presentations or difficult conversations.\n\n## Technique 3: Body Scan Meditation\n\nA systematic relaxation practice:\n1. Lie down or sit comfortably\n2. Starting with your toes, focus attention on each body part\n3. Notice any tension without trying to change it\n4. Slowly move up through your entire body\n5. Takes 10-15 minutes\n\nIdeal for evening relaxation or when you notice physical tension from stress.\n\n## Technique 4: Mindful Walking\n\nTransform your daily walk into meditation:\n- Feel your feet touching the ground\n- Notice the rhythm of your steps\n- Observe your surroundings without labeling\n- If your mind wanders, gently return to the sensation of walking\n\nNo extra time needed—just mindful awareness during routine walks.\n\n## Technique 5: One-Minute Breath Awareness\n\nThe quickest stress-buster:\n1. Set a timer for one minute\n2. Close your eyes\n3. Simply notice your breath\n4. Don''t control it, just observe\n5. When thoughts arise, acknowledge them and return to the breath\n\nPerfect for micro-breaks throughout your day.\n\n## Building Your Practice\n\nStart with one technique that resonates with you. Practice it daily for a week before adding another. Consistency matters more than duration.\n\n### Pro Tips:\n- Set reminders on your phone\n- Link mindfulness to existing habits (like morning coffee)\n- Be patient with yourself\n- There''s no "perfect" mindfulness—just practice\n\n## The Science\n\nResearch shows regular mindfulness practice:\n- Reduces cortisol (stress hormone)\n- Improves focus and concentration\n- Enhances emotional regulation\n- Strengthens immune function\n- Increases gray matter in the brain\n\nYou don''t need hours of meditation. Even brief, consistent practice creates lasting change.\n\nStart today. Choose one technique. Your calmer self is waiting.',
    'https://images.pexels.com/photos/3822621/pexels-photo-3822621.jpeg',
    (SELECT id FROM categories WHERE slug = 'mental-health'),
    'Emma Chen, LMFT',
    8,
    true
  ),
  (
    'The Complete Guide to Better Sleep: Science-Backed Strategies',
    'complete-guide-better-sleep',
    'Transform your sleep quality with evidence-based techniques that address the root causes of poor sleep.',
    E'# The Complete Guide to Better Sleep: Science-Backed Strategies\n\nSleep is the foundation of health, yet millions struggle with it nightly. This comprehensive guide provides evidence-based strategies to help you achieve the restorative sleep your body needs.\n\n## Why Sleep Matters\n\nQuality sleep isn''t luxury—it''s essential. During sleep, your body:\n- Repairs tissues and builds muscle\n- Consolidates memories\n- Regulates hormones\n- Strengthens immune function\n- Processes emotions\n\n## The Sleep Environment\n\n### Temperature\nKeep your bedroom cool: 60-67°F (15-19°C) is ideal. Your body temperature naturally drops during sleep, and a cool room facilitates this process.\n\n### Darkness\nInvest in blackout curtains or a sleep mask. Even small amounts of light can disrupt melatonin production.\n\n### Noise\nUse white noise machines or earplugs if needed. Consistent, gentle sounds mask disruptive noises.\n\n### Comfort\nYour mattress should support your spine. Replace pillows every 1-2 years and mattresses every 7-10 years.\n\n## The Pre-Sleep Routine\n\n### 3 Hours Before Bed\n- Finish heavy meals\n- Complete intense exercise\n- Limit fluid intake to prevent bathroom trips\n\n### 2 Hours Before Bed\n- Dim lights throughout your home\n- Begin winding down activities\n- Prepare for tomorrow to ease mental load\n\n### 1 Hour Before Bed\n- Stop all screens (blue light disrupts melatonin)\n- Take a warm bath or shower\n- Practice gentle stretching or yoga\n- Read or listen to calming music\n\n### 30 Minutes Before Bed\n- Final bathroom visit\n- Skincare routine\n- Light reading in dim light\n- Gratitude journaling (3 positive things from your day)\n\n## Daily Habits for Better Sleep\n\n### Morning\n- Wake at the same time daily (even weekends)\n- Get sunlight exposure within 30 minutes of waking\n- Avoid snoozing (it fragments sleep architecture)\n\n### Throughout the Day\n- Limit caffeine after 2 PM\n- Exercise regularly, but not too close to bedtime\n- Manage stress with mindfulness practices\n- Take short breaks outdoors when possible\n\n### Evening\n- Eat dinner 3+ hours before bed\n- Avoid alcohol (it disrupts REM sleep)\n- Keep consistent bedtime (within 30 minutes)\n\n## Dealing with Insomnia\n\n### If You Can''t Fall Asleep\nAfter 20 minutes, get up. Do a quiet, non-stimulating activity in dim light until you feel sleepy. Don''t stay in bed awake—it creates negative associations.\n\n### Racing Thoughts\nKeep a notepad by your bed. Write down worries or tomorrow''s tasks to get them out of your head.\n\n### Middle-of-Night Waking\nDon''t check the clock. Practice 4-7-8 breathing:\n- Inhale for 4 counts\n- Hold for 7 counts\n- Exhale for 8 counts\n- Repeat\n\n## Sleep Supplements\n\nConsult your doctor before trying supplements, but research supports:\n- **Magnesium**: Promotes relaxation (300-400mg)\n- **Melatonin**: For circadian rhythm issues (0.5-3mg)\n- **L-theanine**: Reduces anxiety (200mg)\n- **Glycine**: Improves sleep quality (3g)\n\n## When to See a Doctor\n\nSeek professional help if you:\n- Snore loudly or gasp during sleep\n- Experience daytime exhaustion despite adequate sleep time\n- Have difficulty falling asleep 3+ nights per week for months\n- Feel unrefreshed after 7-9 hours of sleep\n\nYou might have sleep apnea or another sleep disorder requiring medical treatment.\n\n## The 30-Day Sleep Challenge\n\n**Week 1**: Fix your schedule—consistent bed and wake times\n**Week 2**: Optimize your environment—cool, dark, quiet\n**Week 3**: Establish pre-sleep routine—1 hour of wind-down\n**Week 4**: Fine-tune—adjust based on what works best\n\nTrack your sleep quality and daytime energy. Most people notice significant improvements within 2 weeks of consistent practice.\n\nRemember: Sleep is a skill you can improve. Be patient with yourself as you build new habits. Your well-rested self is worth the effort!',
    'https://images.pexels.com/photos/3771069/pexels-photo-3771069.jpeg',
    (SELECT id FROM categories WHERE slug = 'sleep-recovery'),
    'Dr. James Patterson',
    10,
    true
  ),
  (
    'Morning Yoga Flow: 15 Minutes to Start Your Day Right',
    'morning-yoga-flow-15-minutes',
    'A gentle yet energizing yoga sequence that awakens your body and centers your mind for the day ahead.',
    E'# Morning Yoga Flow: 15 Minutes to Start Your Day Right\n\nTransform your mornings with this accessible yoga flow designed to wake up your body, calm your mind, and set a positive tone for the entire day. No previous yoga experience needed!\n\n## Why Morning Yoga?\n\nPracticing yoga first thing helps you:\n- Increase flexibility and mobility\n- Boost circulation and energy\n- Reduce morning stiffness\n- Improve focus and mental clarity\n- Start the day with intention\n\n## What You Need\n\n- Yoga mat (or carpeted floor)\n- Comfortable clothing\n- 15 minutes\n- Optional: yoga block or thick book\n\n## The 15-Minute Flow\n\n### 1. Centering (2 minutes)\n\n**Easy Seated Pose (Sukhasana)**\n- Sit cross-legged on your mat\n- Place hands on knees, palms up\n- Close eyes and take 10 deep breaths\n- Set an intention for your day\n\n### 2. Warm-Up (3 minutes)\n\n**Cat-Cow Stretch**\n- Come to hands and knees\n- Inhale: arch back, look up (cow)\n- Exhale: round spine, tuck chin (cat)\n- Repeat 10 times, moving with breath\n\n**Thread the Needle**\n- From hands and knees, reach right arm under left\n- Rest right shoulder and ear on mat\n- Hold for 5 breaths\n- Repeat on left side\n\n### 3. Sun Salutation Sequence (5 minutes)\n\nPerform this flowing sequence 3 times:\n\n**Mountain Pose** → **Arms Overhead** → **Forward Fold** → **Halfway Lift** → **Plank** → **Lower Down** → **Cobra** → **Downward Dog** → **Step Forward** → **Forward Fold** → **Rise Up** → **Mountain Pose**\n\nMove slowly, matching breath to movement:\n- Inhale: lift, open, extend\n- Exhale: fold, twist, ground\n\n### 4. Standing Poses (3 minutes)\n\n**Warrior II**\n- Step feet wide apart\n- Turn right foot out, left foot slightly in\n- Bend right knee over ankle\n- Extend arms parallel to floor\n- Gaze over right fingers\n- Hold 5 breaths\n- Repeat on left side\n\n**Triangle Pose**\n- From Warrior II, straighten front leg\n- Reach forward, then lower hand to shin\n- Extend top arm to sky\n- Hold 5 breaths each side\n\n### 5. Cool Down (2 minutes)\n\n**Seated Forward Fold**\n- Sit with legs extended\n- Hinge at hips, fold forward\n- Relax completely\n- Hold 1 minute\n\n**Supine Twist**\n- Lie on back\n- Hug knees to chest\n- Drop both knees to right\n- Extend arms in T-shape\n- Hold 30 seconds each side\n\n**Final Relaxation**\n- Lie flat on back\n- Let body be completely still\n- Take 5 deep, slow breaths\n- Notice how you feel\n\n## Modifications for Beginners\n\n- **Tight hamstrings?** Bend knees in forward folds\n- **Wrist sensitivity?** Lower to forearms in plank\n- **Balance issues?** Use wall or chair for support\n- **Limited time?** Do just the Sun Salutations\n\n## Tips for Building a Practice\n\n1. **Same time, same place**: Consistency builds the habit\n2. **Start small**: Even 5 minutes daily beats sporadic longer practices\n3. **Be gentle**: Never force into pain\n4. **Breathe**: If you can''t breathe smoothly, ease up\n5. **Skip judgment**: Every day your body feels different\n\n## Progressing Your Practice\n\n### Week 1-2\nFocus on learning the poses. Move slowly, check alignment.\n\n### Week 3-4\nBegin flowing between poses more smoothly. Coordinate breath and movement.\n\n### Month 2+\nAdd variations, hold poses longer, or extend your practice to 20-30 minutes.\n\n## Common Mistakes to Avoid\n\n- Holding your breath\n- Comparing yourself to others\n- Pushing through pain\n- Rushing through poses\n- Skipping final relaxation\n\n## The Mind-Body Connection\n\nYoga is more than physical exercise. As you practice:\n- Notice how your body feels\n- Observe your thoughts without judgment\n- Stay present with your breath\n- Carry this awareness into your day\n\n## Making It Stick\n\nPlace your yoga mat somewhere visible the night before. When you wake up, step onto it before your mind can create excuses. The hardest part is starting—once you begin, you''ll finish.\n\n### Track Your Progress\n\nNote how you feel before and after practice:\n- Energy level (1-10)\n- Mood\n- Physical sensations\n- Mental clarity\n\nYou''ll likely notice positive changes within a week.\n\n## Beyond the Mat\n\nThe real practice happens off the mat. Take the breath awareness, patience, and presence from your morning yoga into meetings, conversations, and challenges throughout your day.\n\nYour future self will thank your present self for rolling out the mat today. Namaste.',
    'https://images.pexels.com/photos/3822354/pexels-photo-3822354.jpeg',
    (SELECT id FROM categories WHERE slug = 'yoga-meditation'),
    'Priya Sharma, RYT-500',
    9,
    true
  ),
  (
    'Building Healthy Habits That Actually Stick',
    'building-healthy-habits-that-stick',
    'Science-based strategies for creating lasting behavior change without relying on willpower alone.',
    E'# Building Healthy Habits That Actually Stick\n\nWhy do New Year''s resolutions fail by February? Because we misunderstand how habits work. This guide reveals the science of habit formation and provides practical strategies to make healthy behaviors automatic.\n\n## The Habit Loop\n\nEvery habit follows a three-part pattern:\n1. **Cue**: Trigger that starts the behavior\n2. **Routine**: The behavior itself\n3. **Reward**: The benefit you gain\n\nUnderstanding this loop is key to building new habits and breaking old ones.\n\n## Why Willpower Fails\n\nWillpower is a limited resource that depletes throughout the day. Relying on motivation alone is like trying to drive cross-country on a single tank of gas—you won''t make it.\n\nInstead, we need to engineer our environment and routines so healthy behaviors become the path of least resistance.\n\n## The 5 Principles of Lasting Change\n\n### 1. Start Ridiculously Small\n\nForget "go big or go home." Start so small that failure is nearly impossible.\n\n**Examples:**\n- Want to exercise daily? Start with one push-up\n- Want to meditate? Start with one breath\n- Want to read more? Start with one page\n\nOnce the behavior becomes automatic, gradually increase duration or intensity.\n\n### 2. Stack Your Habits\n\nAttach new habits to existing ones using this formula:\n\n"After I [EXISTING HABIT], I will [NEW HABIT]"\n\n**Examples:**\n- After I pour my morning coffee, I will do one minute of stretching\n- After I brush my teeth at night, I will floss one tooth\n- After I sit down for lunch, I will drink a glass of water\n\nExisting habits serve as automatic cues for new behaviors.\n\n### 3. Design Your Environment\n\nMake good choices obvious and easy; make bad choices invisible and difficult.\n\n**For Healthy Eating:**\n- Place fruit bowl on counter\n- Hide junk food in opaque containers\n- Pre-cut vegetables for easy snacking\n- Keep water bottle on your desk\n\n**For Exercise:**\n- Lay out workout clothes the night before\n- Keep yoga mat rolled out\n- Put walking shoes by the door\n- Subscribe to a gym near work or home\n\n**For Better Sleep:**\n- Use app blockers after 9 PM\n- Keep phone charger outside bedroom\n- Set up bedside reading lamp\n- Prepare herbal tea station\n\n### 4. Track Without Judgment\n\nWhat gets measured gets managed. Use a simple tracking method:\n\n- Put X on calendar for each day you complete the habit\n- Don''t break the chain\n- If you miss a day, never miss two in a row\n- Focus on consistency over perfection\n\nResearch shows people who track habits are 2x more likely to succeed.\n\n### 5. Celebrate Small Wins\n\nYour brain needs immediate rewards. After completing your habit:\n- Say "Victory!" or fist pump\n- Check it off with satisfaction\n- Tell someone about your success\n- Give yourself a mental high-five\n\nPositive emotions cement habits faster than guilt or shame.\n\n## The Two-Minute Rule\n\nWhen starting a new habit, it should take less than two minutes to do:\n- "Exercise for 30 minutes" becomes "Put on workout clothes"\n- "Study for an hour" becomes "Open my textbook"\n- "Eat healthier" becomes "Eat one vegetable"\n\nThe goal is to show up. Once you start, you''ll often continue beyond two minutes.\n\n## Dealing with Setbacks\n\nYou will miss days. Here''s how to recover:\n\n1. **Acknowledge without shame**: "I missed yesterday"\n2. **Analyze objectively**: What got in the way?\n3. **Adjust if needed**: Was the habit too ambitious?\n4. **Restart immediately**: Do it today, even if just for 30 seconds\n\nPerfection isn''t the goal—persistence is.\n\n## The 30-60-90 Day Timeline\n\n**Days 1-30: Awkward Phase**\nFeels forced and requires conscious effort. Focus on consistency over intensity.\n\n**Days 31-60: Uncomfortable Phase**\nStarts feeling more natural but still requires effort. Resist the urge to quit.\n\n**Days 61-90: Unstoppable Phase**\nBecomes automatic. Not doing it feels strange. Habit is locked in.\n\n## Building Multiple Habits\n\nDon''t try to change everything at once. Master one habit before adding another:\n\n**Month 1**: Morning hydration\n**Month 2**: Keep morning hydration + add 10-minute walk\n**Month 3**: Keep both + add vegetables at lunch\n\nBy year''s end, you''ll have 12 new healthy habits.\n\n## Habit Stacking Routine Examples\n\n**Morning Routine:**\n1. Alarm goes off → drink water by bedside\n2. Drink water → do 1-minute stretch\n3. Finish stretch → make bed\n4. Make bed → meditate 2 minutes\n5. Meditate → healthy breakfast\n\n**Evening Routine:**\n1. Arrive home → change into comfortable clothes\n2. Change clothes → 10-minute walk\n3. Finish walk → prep tomorrow''s healthy lunch\n4. Prep lunch → eat dinner at table (no screens)\n5. Finish dinner → brush and floss\n6. Brush teeth → lay out tomorrow''s clothes\n7. Lay out clothes → read 10 minutes\n8. Read → lights out\n\n## The Power of Identity\n\nInstead of "I want to run a marathon" (goal), shift to "I am a runner" (identity).\n\nEvery action is a vote for who you want to become:\n- Write one sentence → vote for writer identity\n- Do one push-up → vote for athlete identity\n- Eat one vegetable → vote for healthy person identity\n\nFocus on becoming the type of person who does the behavior, not just achieving the outcome.\n\n## Common Traps to Avoid\n\n1. **All-or-nothing thinking**: Some is better than none\n2. **Waiting for motivation**: Action creates motivation, not the reverse\n3. **Optimizing too early**: Consistency first, optimization later\n4. **Comparing to others**: Run your own race\n5. **Ignoring your personality**: Night owl? Don''t force 5 AM wake-ups\n\n## Your Action Plan\n\n1. Choose ONE habit to build\n2. Make it ridiculously small\n3. Stack it with existing routine\n4. Design your environment\n5. Track daily\n6. Celebrate each completion\n7. Commit to 30 days minimum\n\nStart today. Not tomorrow, not Monday—today. Pick the smallest possible version and do it now.\n\nThe person you want to become is built one tiny habit at a time. Who will you become?',
    'https://images.pexels.com/photos/6551415/pexels-photo-6551415.jpeg',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    'Alex Turner, Behavioral Psychologist',
    11,
    true
  )
ON CONFLICT (slug) DO NOTHING;