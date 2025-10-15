# Insight Sphere iOS App - Product Requirements Document

## Executive Summary

**Product Name:** Insight Sphere  
**Platform:** iOS (iPhone, iOS 16+)  
**Target Users:** IT professionals and developers who consume tech content during fragmented time (commutes, breaks)  
**Core Value Proposition:** AI-curated technology insights consumable in 5 minutes or less through progressive disclosure (10 seconds → 90 seconds → 5 minutes)

### Mission Statement
Deliver AI-curated technology insights in 5 minutes or less, designed for IT professionals who need to stay current during fragmented time periods like commutes.

---

## Problem & Solution

### Problem Statement
- 41% of IT professionals anticipate downloading more content but lack time
- Attention spans dropped to 8.25 seconds (2025)
- 84% consume content during fragmented time periods
- Information overload prevents staying current with AI/tech developments
- Too many newsletters, articles too long for quick consumption

### Solution
Progressive disclosure with 3-layer structure:
1. **Layer 1 (10 seconds):** Headline + TL;DR - decide if interested
2. **Layer 2 (90 seconds):** 3-5 bullet points - scan key insights
3. **Layer 3 (5 minutes):** Full analysis - deep dive when time permits

**Curation:** Monitor 1,000+ sources → deliver 8-12 daily insights  
**Design:** Mobile-first with visual hierarchy and scannable format

---

## User Personas

### Primary Persona: Alex Chen - The Commuting Developer (60%)
**Demographics:**
- Age: 28-35
- Role: Senior Software Engineer / Tech Lead
- Location: Urban area, 45-minute commute
- Income: $120k-180k

**Behavior Patterns:**
- Reads during morning commute (train/bus)
- Checks phone during work breaks
- Saves articles for evening deep-dives
- Follows 20+ tech newsletters (overwhelmed)

**Goals:**
- Stay current with AI/ML developments
- Learn about new tools during commute
- Share interesting findings with team

**Pain Points:**
- Too many newsletters, not enough time
- Articles too long for fragmented reading
- Hard to assess quality quickly
- FOMO from missing important developments

**Quote:** *"I subscribe to 15 newsletters but only read 2-3. I need something that respects my time and gives me just what I need to stay relevant."*

### Secondary Persona: Maya Rodriguez - The Technical Manager (25%)
**Demographics:**
- Age: 35-45
- Role: Engineering Manager / CTO
- Hybrid work setup
- Income: $180k-250k+

**Behavior:** Reads early morning before meetings, needs strategic insights not hands-on details, makes technology adoption decisions

**Goals:** Understand strategic AI trends, evaluate tools for team, stay credible with engineers

### Tertiary Persona: Jordan Kim - The Career Switcher (15%)
**Demographics:**
- Age: 25-35
- Role: Junior Developer / Career Switcher
- Learning intensively
- Income: $60k-100k

**Special Needs:** Foundational context, learning resources links, understanding why things matter

---

## Core Design Principles (Research-Backed)

1. **Progressive Bullets** - Users "gravitate toward bullets with fervor" (Nielsen Norman Group), 40% higher completion rates
2. **Visual-First for Technical Content** - Visual information processes 60,000x faster than text
3. **Mobile-Optimized Hierarchy** - 1.7-second decision window on mobile requires immediate value
4. **Technical Credibility** - Include specific details, named technologies, acknowledge trade-offs

---

## MVP Feature Requirements (P0 - Must Have)

### 1. Onboarding Flow

#### 1.1 Welcome Screen
- Hero image with tagline: "5-minute tech insights for busy you"
- Three value propositions displayed:
  - 🎯 Curated: 8-12 best insights from 1000+ sources daily
  - ⚡ Quick: 10s scan, 90s review, or 5min deep-dive
  - 💻 Technical: Code examples, architecture diagrams, specific details
- "Get started" CTA button (primary blue)
- "Login"

#### 1.2 Interest Selection Screen
please refer to @2personalize.html
please refer to @3onboarding.html

#### 1.3 Tutorial Screens (3 screens with skip option)

**Screen 1: Layer 1 Introduction**
- Visual: Show collapsed insight card
- Text: "Scan headlines in 10 seconds. Tap to see key points."
- Highlight the expandable area

**Screen 2: Layer 2 Introduction**
- Visual: Show expanded card with bullets
- Text: "Review 3-5 key insights in 90 seconds. Tap 'Dive Deep' for full analysis."
- Highlight bullet points and "Dive Deep" button

**Screen 3: Actions Introduction**
- Visual: Show save/share icons
- Text: "Swipe right to save. Tap share to send to colleagues. Mark as read when done."
- Demonstrate swipe gesture

**Common Elements:**
- Progress dots at bottom (3 dots, current dot highlighted)
- "Skip" button (top-right)
- "Next" button (bottom)
- "Get Started" button on final screen

---

### 2. Main Feed (Today's Insights)
please refer to @4mainpage.html
#### 2.1 Feed Header

#### 2.2 Insight Card - Layer 1 (Collapsed State)
please refer to @5insightcollapsed.html

**Interactions:**
- **Tap anywhere on card:** Expand to Layer 2 (smooth animation, 300ms)
- **Swipe right:** Save to "Saved" tab (show confirmation toast)
- **Tap save icon:** Toggle save state (filled/outlined bookmark)
- **Tap share icon:** Open iOS share sheet
- **Long-press:** Show context menu (Save, Share, Hide, Report)

#### 2.3 Insight Card - Layer 2 (Expanded State)

**Expanded Card Structure:**

please refer to @5insights.html

**Specifications:**

**Header Section (unchanged from Layer 1):**
- Category, headline, TL;DR, metadata preserved
- Collapse button: "▲" (top-right, near actions)

**Key Points Section:**
- Section header: "Key Points" (14pt, semibold, gray)
- Estimated read time: "(90 sec read)" in lighter gray
- Horizontal separator line above section

**Bullet Point Structure (3-5 bullets):**
- **Bullet marker:** Colored dot matching category (8px diameter)
- **Sub-headline:** Bold, 14-16pt, dark gray, 5-7 words
- **Supporting text:** Regular weight, 14pt, gray, 2-3 sentences (40-80 words)
- **Inline expand:** "[Read more ↓]" link (optional, for bullets with extra detail)
- **Spacing:** 16px between bullets

**Action Button:**
- "Dive Deep (5 min) →" button
- Full width, centered
- Blue background (#2563EB)
- White text, semibold, 16pt
- Height: 44px
- Corner radius: 8px
- Margin top: 20px

**Card Specifications:**
- Height: Expands to ~500-600px (dynamic based on content)
- Smooth animation transition: 300ms ease-in-out
- Maintains scroll position in feed
- Auto-scrolls card to top of screen on expansion (if card top is above viewport)

**Interactions:**
- **Tap ▲ (collapse):** Return to Layer 1 state (300ms animation)
- **Tap "Dive Deep" button:** Navigate to Layer 3 (full screen)
- **Tap "[Read more ↓]":** Expand inline to show additional 50-100 words for that bullet point
- **Swipe right on card:** Still works - save functionality
- **All other Layer 1 interactions:** Remain functional

---

### 3. Layer 3 - Full Article View

#### 3.1 Navigation Bar
```
┌─────────────────────────────────────┐
│ ← Back              💾  ↗️          │
│ ━━━━━━━━                            │ ← Progress bar
└─────────────────────────────────────┘
```

**Elements:**
- Back button: "← Back" (16pt, blue, top-left)
- Progress bar: Shows reading progress (3px height, blue fill)
- Actions: Save and Share icons (top-right)

#### 3.2 Article Header

```
┌─────────────────────────────────────┐
│ [AI Models]                         │
│                                     │
│ OpenAI Releases GPT-5 Alpha         │
│                                     │
│ [TechCrunch Logo] TechCrunch        │
│ Oct 14, 2025 • 5 min read          │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │                                 │ │
│ │      [Hero Image 16:9]          │ │
│ │                                 │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ TL;DR: New model shows 40%      │ │
│ │ improvement in reasoning tasks   │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

**Specifications:**
- **Category tag:** Same as Layer 1/2
- **Headline:** 24pt, bold, black, multiple lines allowed
- **Source attribution:** 
  - Source logo (24x24px) + source name
  - 14pt, clickable (future: opens source profile)
- **Metadata:** Published date + read time estimate (12pt, gray)
- **Hero image:** 
  - 16:9 aspect ratio
  - Full width with 16px horizontal margins
  - Corner radius: 12px
  - Alt text for accessibility
  - Lazy loading
  - Tap to view full-screen (pinch to zoom)
- **TL;DR box:** Repeated from previous layers for context

#### 3.3 Table of Contents (Conditional)
If article has 3+ H3 sections, show collapsible TOC:

```
┌─────────────────────────────────────┐
│ 📋 Table of Contents          [▼]  │
│                                     │
│ • What's New                        │
│ • Technical Details                 │
│ • Performance Benchmarks            │
│ • Availability & Pricing            │
│ • Industry Impact                   │
└─────────────────────────────────────┘
```

**Specifications:**
- Collapsible section (collapsed by default on mobile)
- Each item clickable, smooth scrolls to section
- Current section highlighted as user scrolls
- Light gray background (#F8FAFC)
- 16px padding

#### 3.4 Article Body Content

**Typography:**
- **Body text:** 14pt, line height 1.6, dark gray (#1E293B)
- **H3 headers:** 18pt, semibold, black, margin-top 24px, margin-bottom 12px
- **H4 headers:** 16pt, semibold, dark gray, margin-top 16px, margin-bottom 8px
- **Paragraphs:** Margin-bottom 16px, max-width 680px (centered on iPad)
- **Links:** Blue (#2563EB), underlined on hover
- **Bold:** Semibold weight, used sparingly for key terms
- **Italic:** Used for emphasis, quotes

**Code Blocks:**
```swift
// Dark theme code block
let model = GPT5(
    temperature: 0.7,
    maxTokens: 2048
)

let response = await model.generate(
    prompt: "Explain quantum computing"
)
```

**Specifications:**
- Dark background (#1E293B)
- Syntax highlighting (language-specific)
- 12pt monospace font (SF Mono)
- Horizontal scroll if needed (no wrap)
- Copy button (top-right corner)
- Language label (top-left, e.g., "Swift")
- Padding: 16px
- Corner radius: 8px
- Line numbers (optional, for longer snippets)

**Architecture Diagrams:**
```
┌─────────────────────────────────────┐
│                                     │
│    [Diagram: 5-7 components max]    │
│    - Sans-serif labels              │
│    - Color-coded by function        │
│    - Clear flow arrows              │
│                                     │
│         [Tap to enlarge]            │
└─────────────────────────────────────┘
```

**Specifications:**
- Max width: Full container width minus 32px margins
- Tap to open full-screen view with pinch-to-zoom
- SVG format preferred (scales perfectly)
- Alt text describing the architecture
- Caption below diagram (12pt, gray, italic)

**Pull Quotes:**
```
┌─────────────────────────────────────┐
│ │                                   │
│ │ "GPT-5 represents a fundamental   │
│ │ shift in how we approach AI       │
│ │ reasoning and decision-making."   │
│ │                                   │
│ │ — Sam Altman, OpenAI CEO          │
└─────────────────────────────────────┘
```

**Specifications:**
- Left border: 4px solid blue (#2563EB)
- Padding-left: 20px
- Font size: 16pt (slightly larger than body)
- Italic style
- Attribution: 14pt, regular weight, gray
- Margin: 24px vertical

**Lists:**
- Bulleted lists: Match document style (colored dots)
- Numbered lists: Bold numbers, aligned left
- Nested lists: Indented 20px
- List item spacing: 8px between items

**Images:**
- Full-width with 16px horizontal margins
- Corner radius: 12px
- Captions below (12pt, gray, italic, centered)
- Tap to view full-screen
- Lazy loading (load as user scrolls)

#### 3.5 Article Footer

```
┌─────────────────────────────────────┐
│ ─────────────────────────────────── │
│                                     │
│ 📚 Related Insights                 │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ [Mini card: Related insight 1]  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ [Mini card: Related insight 2]  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ [Mini card: Related insight 3]  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ─────────────────────────────────── │
│                                     │
│ 🔗 Original Source                  │
│ [TechCrunch Logo] Read full article │
│                                     │
│ ─────────────────────────────────── │
│                                     │
│ Was this insight helpful?           │
│ 👍 Helpful    👎 Not helpful        │
└─────────────────────────────────────┘
```

**Related Insights (3-4 cards):**
- Mini version of Layer 1 cards
- Same topic or category
- Algorithm: Most relevant based on user interests + content similarity
- Each card clickable → opens that insight in Layer 3

**Original Source Link:**
- Source logo + "Read full article on [Source Name]"
- Opens in Safari or in-app browser (user preference in settings)
- External link icon

**Feedback Section:**
- Simple thumbs up/down
- Stores feedback for content quality improvement
- Optional: "Tell us more" text field appears if thumbs down

**Spacing:**
- 32px padding between sections
- 48px padding at very bottom (safe area)

#### 3.6 Reading Experience Features

**Progressive Scroll Indicator:**
- Thin progress bar at top shows reading progress (0-100%)
- Updates as user scrolls
- Helps users gauge time investment

**Auto-mark as Read:**
- Automatically mark as read when user:
  - Scrolls to 80% of article, OR
  - Spends 4+ minutes on page
- Visual indicator (checkmark) on card in feed

**Text Size Adjustment (Future):**
- Respect iOS Dynamic Type settings
- Or custom in-app text size slider in settings

---

### 4. Bottom Navigation (Tab Bar)

```
┌─────────────────────────────────────┐
│                                     │
│  🏠      📺      💾      👤 │
│ Today Sources Saved  Profile │
│                                     │
└─────────────────────────────────────┘
```

**Tab Specifications:**

1. **Today (Home)**
   - Icon: House/Home icon
   - Label: "Today"
   - Destination: Main feed
   - Default active tab on app launch

2. **Sources** (P1 - Post-MVP)
   - Icon: Grid/Collection icon
   - Label: "Sources"
   - Destination: Channel management screen
   - Badge: Shows new channels added (red dot)

3. **Saved**
   - Icon: Bookmark icon
   - Label: "Saved"
   - Destination: Saved items list
   - Badge: Shows count of unread saved items (if > 0)

4. **Profile**
   - Icon: Person icon
   - Label: "Profile"
   - Destination: Settings and account

**Visual States:**
- **Active tab:** Blue icon (#2563EB) + blue label, icon filled
- **Inactive tabs:** Gray icon (#94A3B8) + gray label, icon outlined
- **Disabled tabs (Pre-P1):** Lighter gray, show "Coming Soon" tooltip on tap

**Specifications:**
- Height: 56px + safe area inset (bottom)
- Background: White with subtle top border
- Icons: 24x24px, SF Symbols
- Labels: 10pt, below icons
- Tab width: Equal distribution (20% each)
- Tap area: Full tab width/height for easy tapping

---

### 5. Saved Items Tab

#### 5.1 Saved List View

```
┌─────────────────────────────────────┐
│ ← Saved              Sort [▼]  Edit │
│                                     │
│ 12 saved insights                   │
│                                     │
│ [Filter: All ▼] [Unread first ▼]   │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ [Same Layer 1 card format]      │ │
│ │ ← Swipe to remove               │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ [Another saved card]            │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

**Header:**
- Title: "Saved" (20pt, bold)
- Sort button: Opens sort menu (Recent, Oldest, Unread first)
- Edit button: Enables multi-select mode

**Filters (Below header):**
- Category filter: "All", "AI Models", "Tools", "Research", "Policy"
- Sort filter: "Unread first", "Recent", "Oldest"

**List:**
- Same card format as main feed (Layer 1)
- Additional indicator: Read/Unread status (blue dot for unread)
- Swipe left: Remove from saved (with undo option)
- Tap card: Opens in Layer 2/3 (remembers last view state)

**Empty State:**
```
┌─────────────────────────────────────┐
│                                     │
│          📑                         │
│                                     │
│     No saved insights yet           │
│                                     │
│  Swipe right on any insight in      │
│  the feed to save it for later      │
│                                     │
└─────────────────────────────────────┘
```

### 6. Settings & Profile Tab

```
┌─────────────────────────────────────┐
│ Settings                            │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │  👤  Alex Chen                  │ │
│ │      alex@example.com           │ │
│ │                              →  │ │
│ └─────────────────────────────────┘ │
│                                     │
│ PREFERENCES                         │
│ Interests                        →  │
│ Notifications                    →  │
│ Reading Preferences              →  │
│ Theme                            →  │
│                                     │
│ ACCOUNT                             │
│ Subscription (Free)              →  │
│ Usage Stats                      →  │
│                                     │
│ SUPPORT                             │
│ Help & Support                   →  │
│ Send Feedback                    →  │
│ About                            →  │
│                                     │
│ Sign Out                            │
└─────────────────────────────────────┘
```

#### 6.1 Account Section

**Profile Cell:**
- Profile photo (circular, 60x60px)
- Name (16pt, bold)
- Email address (14pt, gray)
- Tap → Account details page
  - Edit name
  - Edit email
  - Change password
  - Delete account (with confirmation)

**Usage Stats:**
- Insights read this week: [Number]
- Current reading streak: [Number] days
- Total insights read: [Number]
- Most-read category: [Category]
- Graph: Reading activity over last 30 days

#### 6.2 Preferences

**Interests Management:**
- Shows currently selected topics (from onboarding)
- Tap to add/remove topics
- Same visual interface as onboarding
- Save button to update preferences
- Affects content in "Today" feed

**Notifications:**
```
Daily Digest                     [Toggle]
  Delivery time: 7:00 AM            [▼]

Breaking News Alerts            [Toggle]

Weekly Summary                  [Toggle]
  Every Sunday at 8:00 AM

Per-Channel Notifications (P2)
  Configure by source                →

Quiet Hours
  Do Not Disturb: 10 PM - 7 AM   [Toggle]
```

**Reading Preferences:**
```
Default View
  ○ Collapsed (Layer 1)
  ● Expanded bullets (Layer 2)
  ○ Full article (Layer 3)

Estimated Reading Speed
  ● Average (238 WPM)
  ○ Technical (150 WPM)
  ○ Fast (300 WPM)

Auto-mark as Read
  When scrolled [80%] of article   [▼]
  Or after [4] minutes             [▼]
```

**Theme:**
```
○ Light
○ Dark  
● System (follows iOS setting)
```

#### 6.3 Other Settings

**Data Usage:**
- Download images on WiFi only: [Toggle]
- Download articles for offline: [Toggle]
- Clear cache: [Button] (Shows cache size)

**Privacy:**
- Analytics and crash reports: [Toggle]
- Personalized recommendations: [Toggle]
- Privacy Policy → [Link]
- Terms of Service → [Link]

**Help & Support:**
- FAQ → Opens in-app web view
- Contact Us → Opens email to support@insightsphere.app
- Feature Requests → Opens form or link

**About:**
- App Version: 1.0.0 (Build 123)
- What's New → Shows release notes
- Rate the App → Opens App Store
- Follow us on X/Twitter → [Link]

**Sign Out:**
- Red text button at bottom
- Confirmation alert before signing out
- Clears local data except saved items

---

## Technical Requirements

### Architecture

**Pattern:** MVVM (Model-View-ViewModel)  
**Language:** Swift  
**UI Framework:** SwiftUI  
**Minimum iOS Version:** iOS 16.0+  
**Device Support:** iPhone only for MVP (iPad in Phase 3)

### Key Technologies

**Networking:**
- URLSession + Combine for API calls
- RESTful API (JSON)
- API base URL: `https://api.insightsphere.app/v1/`

**Local Storage:**
- SwiftData for:
  - Saved insights
  - User preferences
  - Reading history
  - Cached articles for offline
- Maximum cache: 500 MB (auto-cleanup older items)

**Image Loading:**
- Kingfisher library for:
  - Async image loading
  - Memory and disk caching
  - Placeholder images
  - Fade-in animations

**Authentication:**
- Token-based auth (JWT)
- Biometric authentication (Face ID / Touch ID) option
- Keychain for secure token storage

**Analytics:**
- Track key events:
  - App launches
  - Insight views (Layer 1, 2, 3)
  - Time spent per layer
  - Save/share actions
  - Category preferences
  - Completion rates
- Privacy-focused (no PII)
- Use native analytics or Firebase

**Push Notifications:**
- APNs (Apple Push Notification service)
- Notification types:
  - Daily digest (scheduled local notification if API fails)
  - Breaking news (remote, high priority)
  - Weekly summary (scheduled)
- Deep linking to specific insights

### API Endpoints (Backend Contract)

#### Authentication
```
POST /auth/register
POST /auth/login
POST /auth/refresh-token
POST /auth/logout
```

#### Insights
```
GET /insights/today
  Query params: ?categories=ai-models,tools&offset=0&limit=20
  Response: Array of Insight objects

GET /insights/{id}
  Response: Full Insight object with article content

GET /insights/saved
  Response: Array of saved Insight objects

POST /insights/{id}/save
  Response: Success/error

DELETE /insights/{id}/save
  Response: Success/error

POST /insights/{id}/mark-read
  Body: { "readPercentage": 80, "timeSpent": 240 }
  Response: Success/error

POST /insights/{id}/feedback
  Body: { "helpful": true, "comment": "..." }
  Response: Success/error
```

#### User Preferences
```
GET /user/preferences
  Response: User preferences object

PUT /user/preferences
  Body: { "interests": [...], "notifications": {...} }
  Response: Updated preferences

GET /user/stats
  Response: Reading statistics
```

#### Sources (P1)
```
GET /sources
  Query params: ?type=podcast&offset=0&limit=50
  Response: Array of Source objects

GET /sources/{id}
  Response: Source details + recent insights

POST /sources/{id}/follow
DELETE /sources/{id}/follow
```

### Data Models

```swift
struct Insight: Codable, Identifiable {
    let id: String
    let title: String
    let tldr: String
    let category: Category
    let source: Source
    let publishedAt: Date
    let readTimeMinutes: Int
    let heroImageURL: URL?
    
    // Layer 2
    let keyPoints: [KeyPoint]
    
    // Layer 3
    let fullContent: ArticleContent?
    let relatedInsights: [String] // IDs
    
    // Metadata
    var isSaved: Bool
    var isRead: Bool
    var readPercentage: Int
}

struct KeyPoint: Codable, Identifiable {
    let id: String
    let headline: String
    let summary: String
    let expandedContent: String?
}

struct ArticleContent: Codable {
    let sections: [ContentSection]
    let tableOfContents: [TOCItem]?
}

struct ContentSection: Codable, Identifiable {
    let id: String
    let type: ContentType // text, code, image, diagram, quote
    let content: String
    let metadata: [String: String]? // Language for code, caption for images, etc.
}

enum ContentType: String, Codable {
    case text, heading3, heading4, code, image, diagram, quote, list
}

struct Source: Codable, Identifiable {
    let id: String
    let name: String
    let logoURL: URL
    let type: SourceType // podcast, youtube, newsletter, twitter
    let websiteURL: URL?
}

enum SourceType: String, Codable {
    case podcast, youtube, newsletter, twitter, blog
}

enum Category: String, Codable, CaseIterable {
    case aiModels = "ai-models"
    case tools = "tools"
    case research = "research"
    case policy = "policy"
    
    var displayName: String {
        switch self {
        case .aiModels: return "AI Models"
        case .tools: return "Tools"
        case .research: return "Research"
        case .policy: return "Policy"
        }
    }
    
    var color: Color {
        switch self {
        case .aiModels: return .blue
        case .tools: return .green
        case .research: return .purple
        case .policy: return .orange
        }
    }
}

struct UserPreferences: Codable {
    var interests: [String] // Topic IDs
    var notifications: NotificationSettings
    var readingPreferences: ReadingSettings
    var theme: ThemeMode
}

struct NotificationSettings: Codable {
    var dailyDigestEnabled: Bool
    var dailyDigestTime: String // "07:00"
    var breakingNewsEnabled: Bool
    var weeklySummaryEnabled: Bool
    var quietHoursEnabled: Bool
    var quietHoursStart: String // "22:00"
    var quietHoursEnd: String // "07:00"
}

struct ReadingSettings: Codable {
    var defaultView: ViewLayer // layer1, layer2, layer3
    var readingSpeed: ReadingSpeed // average, technical, fast
    var autoMarkAsReadPercentage: Int // 80
    var autoMarkAsReadMinutes: Int // 4
}

enum ThemeMode: String, Codable {
    case light, dark, system
}
```

### Performance Requirements

- **App launch:** < 2 seconds to interactive (cold start)
- **Feed load:** < 1 second on WiFi, < 3 seconds on 4G
- **Layer transitions:** < 300ms animation
- **Image load:** < 500ms for hero images (with caching)
- **Memory usage:** < 150 MB under normal use
- **Battery impact:** Minimal (< 5% battery drain per 30-min session)
- **Offline support:** 
  - Saved articles available offline
  - Graceful degradation when offline
  - Queue actions (save, mark read) to sync when online

### Error Handling

**Network Errors:**
- No internet: Show cached content + "You're offline" banner
- API error (500): Show "Something went wrong, try again" with retry button
- Timeout: Show "Taking longer than usual" with retry option

**Empty States:**
- No insights today: "Check back tomorrow for new insights" with illustration
- No saved items: "Save insights to read later" with hint
- No search results: "Try different keywords" with suggestions

**Loading States:**
- Feed: Skeleton screens (3-4 placeholder cards with shimmer effect)
- Images: Gray placeholder with icon
- Layer expansion: Smooth animation, no flash of loading

### Accessibility

- **VoiceOver:** Full support with meaningful labels
- **Dynamic Type:** Respect iOS text size settings
- **Color contrast:** WCAG AA compliant (4.5:1 for text)
- **Tap targets:** Minimum 44x44pt
- **Keyboard navigation:** Support for external keyboards (iPad)
- **Reduce motion:** Respect system setting, use simpler animations

---

## MVP Timeline (12 Weeks)

### Week 1-2: Setup & Architecture
- Xcode project setup (SwiftUI app with MVVM)
- Design system creation:
  - Color palette (semantic colors)
  - Typography scale
  - Component library (buttons, cards, etc.)
  - SF Symbols icon set
- Backend API scaffolding (if building in-house)
- Database schema design
- CI/CD pipeline (GitHub Actions or similar)
- Git repository setup with branching strategy

**Deliverables:**
- Working project with basic navigation
- Design system documented
- API endpoints defined (contract)

### Week 3-4: Onboarding & Core UI
- Onboarding screens:
  - Welcome screen with animations
  - Interest selection (multi-select tags)
  - 3-screen tutorial with skip option
- Main feed UI:
  - Navigation bar with filters
  - Layer 1 card component
  - Pull-to-refresh
  - Skeleton loading states
- Bottom tab bar navigation
- Basic data models (Swift structs)
- API integration foundation (network layer)

**Deliverables:**
- Complete onboarding flow
- Main feed UI (static data)
- Tab navigation working

### Week 5-6: Progressive Disclosure
- Layer 2 expansion:
  - Card expansion animation (smooth 300ms)
  - Bullet points rendering
  - Inline expansion for bullets
  - Collapse functionality
- Layer 3 full article view:
  - Scrollable article layout
  - Progress bar at top
  - Typography and spacing
  - Back navigation
- Content rendering engine:
  - Markdown or HTML parsing
  - Text rendering
  - Image lazy loading
- Transition animations between layers
- State management (remember last view layer)

**Deliverables:**
- Working 3-layer progressive disclosure
- Smooth animations
- Article rendering with real content

### Week 7-8: Core Features
- Save functionality:
  - Swipe-right to save gesture
  - Save/unsave toggle
  - Local storage (SwiftData)
  - Sync with backend
  - Saved tab implementation
- Category filtering:
  - Horizontal scrollable filter chips
  - Filter logic
  - Update UI based on selection
- Share functionality:
  - Native iOS share sheet
  - Deep linking (for sharing specific insights)
  - Share preview with image
- Mark as read:
  - Auto-mark based on scroll percentage
  - Auto-mark based on time spent
  - Manual mark/unmark
  - Visual indicators
- Pull-to-refresh:
  - Refresh feed
  - Show new insights count
  - Animation

**Deliverables:**
- Complete save/share/filter features
- Saved tab functional
- Mark as read working

### Week 9-10: Settings & Backend
- Settings screens:
  - Profile/account view
  - Interests management (edit topics)
  - Notification preferences
  - Reading preferences
  - Theme selection (light/dark/system)
  - About and support
- Notification system:
  - Local notifications for daily digest
  - Remote notifications setup (APNs)
  - Notification permissions request
  - Deep linking from notifications
- Backend curation pipeline (if in-house):
  - Content scraping/fetching from sources
  - AI summarization (Claude API)
  - Curation algorithm (ranking)
  - Daily batch processing
  - API endpoints implementation
- User preferences sync:
  - Save preferences to backend
  - Load on app launch
  - Update in real-time
- Authentication:
  - Sign up / Log in screens
  - Token management
  - Biometric auth option
  - Keychain integration

**Deliverables:**
- Complete settings functionality
- Notifications working
- User accounts and auth
- Backend serving curated content

### Week 11-12: Polish & Testing
- Bug fixes:
  - Fix crashes
  - Handle edge cases
  - Memory leaks
  - Performance issues
- Performance optimization:
  - Reduce app launch time
  - Optimize image loading
  - Reduce memory footprint
  - Database query optimization
- UI polish:
  - Animations refinement
  - Micro-interactions
  - Haptic feedback
  - Loading states
  - Error states
  - Empty states
- Testing:
  - Unit tests for ViewModels
  - Integration tests for API
  - UI tests for critical flows
  - Manual testing on multiple devices
  - TestFlight internal testing (10-20 people)
- App Store preparation:
  - Screenshots (all required sizes)
  - App preview video
  - App Store description
  - Keywords and metadata
  - Privacy policy and terms
  - App icon (all sizes)
- Final QA pass
- App Store submission

**Deliverables:**
- Production-ready app
- All bugs fixed
- App Store submission
- TestFlight beta available

---

## Success Metrics

### Technical Metrics
- ✓ App launch time < 2 seconds
- ✓ Feed loads in < 1 second on WiFi
- ✓ Layer transitions < 300ms
- ✓ Zero crashes in normal operation
- ✓ Works offline for saved content
- ✓ Memory usage < 150MB

### User Experience Metrics
- ✓ 80%+ complete onboarding
- ✓ 60%+ return next day (Day 1 retention)
- ✓ 5 minutes average session time
- ✓ 3+ insights viewed per session
- ✓ 10%+ save rate
- ✓ 4.0+ App Store rating (after 50+ reviews)

### Engagement Metrics (Post-Launch)
- Daily Active Users (DAU)
- Weekly Active Users (WAU)
- DAU/MAU ratio (stickiness)
- Session frequency (sessions per user per day)
- Insights viewed per session
- Layer 2 expansion rate (target: 40-50%)
- Layer 3 deep dive rate (target: 20-30%)
- Save rate per insight (target: 15-25%)
- Share rate (target: 8-12%)
- Completion rate (% who scroll to end of Layer 3)

### Retention Metrics
- Day 1 retention: 60%+
- Day 7 retention: 40%+
- Day 30 retention: 25%+
- Reading streak length (avg days)
- Churn rate
- Reactivation rate (users who return after 7+ days inactive)

### Content Quality Metrics
- Feedback rating (thumbs up/down ratio)
- Time spent per insight (by layer)
- Category preferences (which categories most engaged)
- Source popularity
- NPS score (survey users monthly)

---

## Launch Strategy

### Phase 1: Private Beta (Week 13-14)
- **Audience:** 50-100 developers from your network
- **Distribution:** TestFlight
- **Focus:** 
  - Validate core UX and progressive disclosure
  - Test content quality and curation
  - Fix critical bugs
  - Gather qualitative feedback
- **Activities:**
  - Daily check-ins on feedback
  - Bug tracking and fixing
  - Iterate on UX issues
  - Validate value proposition

**Success Criteria:**
- 80%+ complete onboarding
- 50%+ open app daily during beta
- 4.0+ average feedback rating
- <5 critical bugs

### Phase 2: Public Beta (Week 15-16)
- **Audience:** 500-1000 users
- **Distribution:** TestFlight (public link)
- **Channels:**
  - Product Hunt (launch post)
  - Hacker News (Show HN)
  - Reddit r/programming, r/MachineLearning
  - Twitter/X announcement
  - Tech Slack communities
- **Focus:**
  - Gather quantitative metrics
  - Monitor server performance and scaling
  - Refine content curation based on data
  - A/B test key features if needed

**Success Criteria:**
- 1000+ beta signups
- 60%+ Day 1 retention
- Server handles load without issues
- 4.2+ average rating

### Phase 3: App Store Launch (Week 17)
- **Date:** TBD (soft launch vs. big bang)
- **Marketing:**
  - Product Hunt (aim for top 5 of the day)
  - Hacker News post
  - Press release to tech blogs
  - Twitter/X campaign
  - Reddit AMAs
  - Content marketing (blog post: "Why we built Insight Sphere")
  - Reach out to tech influencers
- **Launch Monitoring:**
  - 24/7 monitoring first 48 hours
  - Rapid response team for issues
  - Daily metrics review
  - App Store review monitoring

**Week 1-2 Goals:**
- 5,000+ downloads
- 4.0+ App Store rating (minimum)
- 60%+ Day 1 retention
- Featured in App Store (hopeful)
- 500+ daily active users by end of Week 2

---

## Post-MVP Roadmap

### Phase 2: Search & Discovery (Months 4-6)

**Features:**
1. **Search Functionality**
   - Full-text search across all insights
   - Search history (recent searches)
   - Suggested searches based on interests
   - Filter results by:
     - Date range (last 7 days, 30 days, all time)
     - Category
     - Source type
     - Read/unread status
   - Sort results by relevance, date, most saved
   - Highlight search terms in results

2. **Sources Management Tab**
   - Browse all sources organized by:
     - Podcasts (e.g., Lex Fridman, All-In)
     - YouTube Channels (e.g., Two Minute Papers)
     - Newsletters (e.g., Import AI, TLDR)
     - X/Twitter Influencers (e.g., @karpathy, @sama)
   - Each source shows:
     - Logo and name
     - Category tags
     - Follow/unfollow toggle
     - Recent insights from source
   - Source detail page:
     - Description
     - Website link
     - Insights published (list)
     - Notification settings per channel
   - Suggest new sources (user submissions)

3. **Visual Enhancements**
   - Architecture diagrams for 20-30% of technical content
     - 5-7 components maximum
     - Color-coded by function
     - Tap to enlarge with pinch-to-zoom
   - Enhanced code syntax highlighting
   - Interactive charts and graphs (where applicable)
   - Dark mode optimization and polish
   - Custom color themes (optional)

4. **Reading Analytics Dashboard**
   - Weekly reading stats:
     - Insights read this week
     - Time spent reading
     - Top categories
     - Reading streak
   - Monthly view with calendar
   - Category breakdown (pie chart)
   - Reading goals:
     - Set daily/weekly goals
     - Track progress
     - Achievements/badges
   - Export reading history (CSV)

**Metrics Focus:**
- Search usage rate (% of users who search)
- Source follow rate (avg sources followed per user)
- Impact of diagrams on engagement
- Analytics page views

### Phase 3: Personalization & Organization (Months 7-9)

**Features:**
1. **AI Personalization Engine**
   - Learn from reading behavior:
     - Topics you engage with most
     - Time of day you read
     - Preferred content length
     - Categories you skip
   - Personalized "For You" feed:
     - Reorder insights by predicted interest
     - Surface similar content to what you've saved
     - Hide less relevant categories
   - Smart notification timing:
     - Send daily digest when you typically read
     - Breaking news only for topics you care about
   - Adaptive content difficulty:
     - Show more beginner content if skipping advanced
     - Gradually increase complexity as you engage

2. **Advanced Organization**
   - Custom folders and collections:
     - Create folders (e.g., "To Review with Team", "Q1 Research")
     - Move saved insights to folders
     - Nested folders (max 2 levels)
   - Tagging system:
     - Add custom tags to insights
     - Filter by tags
     - Auto-tag based on content
   - Archive functionality:
     - Archive read insights to declutter
     - Archived insights searchable
   - Bulk operations:
     - Select multiple insights
     - Move to folder, tag, archive, delete

3. **Export and Integration**
   - Export to note-taking apps:
     - Notion (via API)
     - Obsidian (markdown export)
     - Apple Notes
     - Evernote
   - Export formats:
     - Markdown
     - PDF
     - HTML
   - Automated exports:
     - Weekly digest to email
     - Daily saves to Notion

4. **Audio Features**
   - Text-to-speech for insights:
     - High-quality voices (iOS built-in)
     - Playback controls (play, pause, skip)
     - Speed adjustment (0.5x - 2x)
   - Background audio:
     - Continue playing when app backgrounded
     - Lock screen controls
     - AirPods integration
   - CarPlay support:
     - Listen to insights while driving
     - Voice commands

**Metrics Focus:**
- Personalization accuracy (CTR on "For You" vs. "Today")
- Folder usage rate
- Export usage
- Audio playback rate and completion

### Phase 4: Community & Premium (Months 10-12)

**Features:**
1. **Social and Community**
   - User profiles:
     - Public profile with reading stats
     - Interests and topics
     - Shared collections
   - Follow other users:
     - See what they're saving
     - Get notified of their public collections
   - Comments on insights:
     - Discuss in context
     - Upvote helpful comments
     - Thread replies
   - Community highlights:
     - Most saved insights this week
     - Trending discussions
     - Top contributors
   - Share collections publicly:
     - Curate themed collections
     - Share via link
     - Embed on websites

2. **Creator Tools**
   - Publish your own insights:
     - Markdown editor
     - Preview before publishing
     - Add images, code blocks
     - Category and tags
   - Schedule publishing:
     - Draft → Schedule → Published flow
     - Edit published insights
   - Analytics dashboard:
     - Views, saves, shares
     - Reader retention
     - Comments and feedback
   - Follower management:
     - See who's following
     - Engage with your audience

3. **Premium Subscription**
   - Free tier:
     - 50 saved insights max
     - Standard features
     - Ads (non-intrusive, 1 per 10 insights)
   - Premium tier ($4.99/month or $49/year):
     - Unlimited saved insights
     - Advanced search filters
     - Folder organization (unlimited folders)
     - Export to note-apps
     - Audio features
     - Priority access to new features
     - Ad-free experience
     - Custom data exports
     - Early access to beta features
   - Team plan (future): Shared workspace for companies

4. **API and Integrations**
   - Public API for developers:
     - Read access to public insights
     - Write access for publishing (with auth)
     - Webhooks for new insights
     - Rate limits (generous for free, higher for premium)
   - Zapier integration:
     - Trigger: New insight saved
     - Action: Post to Slack, save to Notion, etc.
   - Browser extension:
     - Save articles from any website to Insight Sphere
     - Right-click → "Save to Insight Sphere"
     - Highlight text → "Create insight"
   - RSS feed export:
     - Personal RSS feed of your saved insights
     - Use in RSS readers

**Metrics Focus:**
- Premium conversion rate (target: 5-8%)
- Community engagement (comments, shares)
- Creator adoption (% of users who publish)
- API usage

---

## Feature Prioritization Framework

Use **RICE** (Reach × Impact × Confidence / Effort) to prioritize post-MVP features:

**Reach:** % of users affected per quarter  
**Impact:** Massive (3), High (2), Medium (1), Low (0.5)  
**Confidence:** High (100%), Medium (80%), Low (50%)  
**Effort:** Person-weeks to build & launch  

**RICE Score = (Reach × Impact × Confidence) / Effort**

**Decision Rule:** Build features with RICE score > 10 first. Validate assumptions with user research and analytics before committing to large efforts.

**Example Calculations:**

| Feature | Reach | Impact | Confidence | Effort | RICE Score | Priority |
|---------|-------|--------|------------|--------|------------|----------|
| Search | 70% | 2 (High) | 100% | 3 weeks | 46.7 | P1 |
| Audio | 30% | 2 (High) | 80% | 4 weeks | 12.0 | P2 |
| Folders | 40% | 1 (Med) | 90% | 2 weeks | 18.0 | P1 |
| Community | 20% | 3 (Massive) | 50% | 8 weeks | 3.8 | P3 |

---

## Key Metrics to Track Post-Launch

### Engagement
- Daily Active Users (DAU)
- Weekly Active Users (WAU)
- Monthly Active Users (MAU)
- DAU/MAU ratio (stickiness target: 40%+)
- Session duration (target: 5 minutes avg)
- Insights viewed per session (target: 3-5)
- Layer 2 expansion rate (target: 40-50%)
- Layer 3 deep dive rate (target: 20-30%)

### Retention
- Day 1, 7, 30, 90 retention
- Churn rate (monthly)
- Reading streak length (avg and distribution)
- Time between sessions (target: <24 hours for daily users)
- Reactivation rate (users who return after 7+ days)
- Cohort retention curves

### Content Quality
- Save rate per insight (target: 15-25%)
- Share rate (target: 8-12%)
- Completion rate (% who read 80%+ of Layer 3)
- Time spent per insight (by layer)
- Thumbs up/down ratio (target: 80%+ positive)
- Category engagement (which categories perform best)
- Source popularity (which sources drive most engagement)

### Acquisition & Growth
- Downloads per day/week/month
- Organic vs. paid acquisition
- App Store conversion rate (listing views → downloads)
- Viral coefficient (K-factor): How many new users does each user bring?
- Referral rate (if referral program implemented)

### Monetization (Post-Premium Launch)
- Free to Premium conversion rate (target: 5-8%)
- Monthly Recurring Revenue (MRR)
- Average Revenue Per User (ARPU)
- Churn rate for premium users (target: <5% monthly)
- Lifetime Value (LTV) vs. Customer Acquisition Cost (CAC)

### Technical
- Crash-free sessions (target: 99.9%+)
- API error rate (target: <0.5%)
- Average API response time (target: <500ms)
- App Store rating (target: 4.5+)
- User-reported bugs (track and trend)

---

## Design System Reference

### Color Palette

**Primary (Blue):**
- Primary: #2563EB (Blue 600)
- Primary Dark: #1E40AF (Blue 700)
- Primary Light: #60A5FA (Blue 400)

**Category Colors:**
- AI Models: #2563EB (Blue 600)
- Tools: #059669 (Green 600)
- Research: #7C3AED (Purple 600)
- Policy: #EA580C (Orange 600)

**Neutral:**
- Black: #0F172A (Slate 900)
- Dark Gray: #1E293B (Slate 800)
- Gray: #64748B (Slate 500)
- Light Gray: #94A3B8 (Slate 400)
- Background Gray: #F1F5F9 (Slate 100)
- Off-white: #F8FAFC (Slate 50)
- White: #FFFFFF

**Semantic:**
- Success: #10B981 (Green 500)
- Warning: #F59E0B (Amber 500)
- Error: #EF4444 (Red 500)
- Info: #3B82F6 (Blue 500)

### Typography

**Font Family:** SF Pro (iOS system font)

**Scale:**
- Headline Large: 24pt, Bold
- Headline Medium: 20pt, Bold
- Headline Small: 18pt, Semibold
- Body Large: 16pt, Regular
- Body: 14pt, Regular
- Body Small: 12pt, Regular
- Caption: 10pt, Regular

**Line Heights:**
- Headlines: 1.2
- Body text: 1.6 (Layer 3 articles)
- Body text: 1.5 (Layer 2 bullets)
- Captions: 1.3

**Font Weights:**
- Regular: 400
- Semibold: 600
- Bold: 700

### Spacing Scale (8pt Grid)

- 4pt, 8pt, 12pt, 16pt, 20pt, 24pt, 32pt, 40pt, 48pt, 64pt

**Usage:**
- Card padding: 16pt
- Section spacing: 24pt
- Button height: 44pt (Apple HIG minimum tap target)
- Icon size: 24x24pt (standard), 20x20pt (small)

### Corner Radius

- Small: 8pt (buttons, tags)
- Medium: 12pt (cards, images)
- Large: 16pt (modal sheets)
- Full: 999pt (pills, profile photos)

### Shadows

**Card Elevation:**
- Level 1: 0 1px 3px rgba(0,0,0,0.1)
- Level 2: 0 4px 6px rgba(0,0,0,0.1)
- Level 3: 0 10px 15px rgba(0,0,0,0.1)

### Icons

**Source:** SF Symbols (iOS system icons)

**Key Icons:**
- Home: house.fill
- Sources: square.grid.2x2
- Saved: bookmark.fill
- Search: magnifyingglass
- Profile: person.fill
- Settings: gearshape.fill
- Share: square.and.arrow.up
- More: ellipsis
- Expand: chevron.down
- Collapse: chevron.up
- Back: chevron.left

---

## Development Best Practices

### Code Organization

```
InsightSphere/
├── App/
│   ├── InsightSphereApp.swift (main app entry)
│   └── AppDelegate.swift (if needed)
├── Models/
│   ├── Insight.swift
│   ├── User.swift
│   └── Source.swift
├── ViewModels/
│   ├── FeedViewModel.swift
│   ├── InsightDetailViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── Onboarding/
│   ├── Feed/
│   ├── InsightDetail/
│   ├── Saved/
│   ├── Settings/
│   └── Components/ (reusable UI components)
├── Services/
│   ├── APIService.swift
│   ├── AuthService.swift
│   ├── StorageService.swift
│   └── NotificationService.swift
├── Utilities/
│   ├── Extensions/
│   ├── Constants.swift
│   └── Helpers.swift
└── Resources/
    ├── Assets.xcassets
    └── Localizable.strings
```

### SwiftUI Best Practices

- **Single Responsibility:** Each view should have one clear purpose
- **Composition:** Break down complex views into smaller components
- **State Management:** Use `@State`, `@Binding`, `@StateObject`, `@ObservedObject` appropriately
- **Environment:** Use `@EnvironmentObject` for app-wide state (e.g., UserSession)
- **Previews:** Provide SwiftUI previews for all views with sample data
- **Accessibility:** Add `.accessibilityLabel()` and `.accessibilityHint()` to custom controls

### Performance Tips

- **Lazy Loading:** Use `LazyVStack` for long lists (feed)
- **Image Caching:** Use Kingfisher for all network images
- **Debouncing:** Debounce search input (wait 300ms after user stops typing)
- **Pagination:** Load feed in batches (20 insights at a time)
- **Background Tasks:** Use background tasks for syncing saved items, not main thread

### Testing Strategy

**Unit Tests:**
- Test ViewModels (business logic)
- Test API service (mocked responses)
- Test data models (encoding/decoding)
- Aim for 70%+ code coverage

**UI Tests:**
- Test critical user flows:
  - Onboarding → Main Feed → View Insight
  - Save Insight → View Saved Tab
  - Settings changes
- Use XCUITest framework

**Manual Testing:**
- Test on multiple devices (iPhone SE, iPhone 14, iPhone 14 Pro Max)
- Test on different iOS versions (iOS 16, 17, 18)
- Test with slow network (Network Link Conditioner)
- Test with VoiceOver enabled

---

## Appendix: Research Summary

This PRD is based on extensive research documented in the attached research report. Key findings:

1. **Progressive disclosure improves 3/5 usability metrics** (learnability, efficiency, error rate) and serves both novice and expert users
2. **Bullets are 40% more effective** than paragraphs for scannable content per Nielsen Norman Group
3. **Mobile reading is 27% slower** than desktop, requiring extra clarity and hierarchy
4. **Attention spans are 8.25 seconds** in 2025, down from 12 seconds in 2000
5. **IT professionals are overwhelmed:** 41% anticipate downloading MORE content despite already consuming 5+ assets per purchase decision
6. **Successful products:**
   - TLDR: 1.6M subscribers, 40% open rate with 8-12 items daily
   - The Hustle: Acquired for $27M using progressive revelation
   - ByteByteGo: 1M+ subscribers with visual-first technical content

**Target Word Counts (Research-Based):**
- Layer 1 TL;DR: 20-30 words (1 sentence)
- Layer 2 Bullets: 300-400 words total (75-90 seconds read)
- Layer 3 Full Article: 600-750 words (5 minutes for technical content)

## Questions for Claude Code

When implementing this PRD with Claude Code, here are key areas where you might need clarification or design decisions:

1. **Backend:** Are you building the backend yourself, or integrating with an existing API? If building, what's your preferred tech stack (Node.js, Python/FastAPI, etc.)? --- YES. building backend on my own. 

2. **Content Curation:** How will insights be curated initially? Manual curation, AI-powered (Claude API), or a hybrid approach? ----> AI powered. Pleas also suguest your plan. 

3. **Authentication:** Do you want email/password, or also support Apple Sign In, Google Sign In? Yes, Support AppleSignIn + Google Signin. 

4. **Analytics:** Which analytics platform? Firebase, Amplitude, custom? ?? -----what does this mean??

5. **