# InsightSphere iOS MVP - Setup Guide

## Overview

This is the MVP (Minimum Viable Product) version of InsightSphere iOS app, featuring:
- **Morandi Blue design system** (#6B8DAA)
- **Bottom tab navigation**: Home, History, Vault, Settings
- **URL input for YouTube/Podcast** with insight generation
- **Featured Collections** grid
- **Progressive disclosure** detail view
- **Favorites with freemium paywall** (10 limit for free users)

---

## Project Structure

```
InsightSphereApp/
├── InsightSphereApp.swift          # Main app entry
├── Models/
│   ├── Insight.swift               # Full insight model (Layer 1, 2, 3)
│   ├── InsightSummary.swift        # Lightweight model for lists
│   └── Collection.swift            # Collection model
├── ViewModels/
│   ├── HomeViewModel.swift
│   ├── HistoryViewModel.swift
│   ├── VaultViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── MainTabView.swift           # Bottom tab navigation
│   ├── Home/
│   │   └── HomeView.swift          # URL input + Collections
│   ├── History/
│   │   └── HistoryView.swift       # Generation history
│   ├── Vault/
│   │   └── VaultView.swift         # Saved favorites
│   ├── Settings/
│   │   └── SettingsView.swift      # User settings
│   ├── InsightDetailView.swift     # Progressive disclosure (existing)
│   └── Components/
│       ├── InsightListItem.swift   # Reusable list item
│       ├── ContentBlockView.swift  # (existing)
│       └── CalloutView.swift       # (existing)
├── Utils/
│   └── DesignSystem.swift          # Colors, fonts, spacing
└── Data/
    └── StaticInsights.swift        # (existing mock data)
```

---

## Design System

### Colors (Morandi Blue Theme)

```swift
// Primary Colors
Color.primary           // #6B8DAA - Morandi Blue
Color.primaryDark       // #5A7A99
Color.primaryLight      // #8BA4BE

// Background Colors
Color.backgroundLight   // #F0F4F8
Color.backgroundCard    // #FFFFFF

// Text Colors
Color.textPrimary       // #334155
Color.textSecondary     // #64748B
Color.textLight         // #94A3B8
```

### Typography (Manrope Font Family)

```swift
Font.displayLarge       // 32pt, bold
Font.titleLarge         // 22pt, semibold
Font.bodyMedium         // 14pt, regular
Font.labelMedium        // 12pt, medium
```

### Spacing & Radius

```swift
Spacing.xs   = 4pt
Spacing.sm   = 8pt
Spacing.md   = 12pt
Spacing.lg   = 16pt
Spacing.xl   = 20pt

CornerRadius.small  = 8pt
CornerRadius.medium = 12pt
CornerRadius.large  = 16pt
```

---

## How to Run

### Prerequisites

1. **Xcode 15+** (for iOS 17 support)
2. **macOS 14+** (Sonoma or later)
3. **Swift 5.9+**

### Steps

1. **Open the project in Xcode**:
   ```bash
   cd /Users/yululiu/Documents/InsightSphere
   open InsightSphereApp.xcodeproj
   ```

   ⚠️ **Note**: If `.xcodeproj` doesn't exist, you'll need to create it:
   - Open Xcode → File → New → Project
   - Choose "iOS App"
   - Name: "InsightSphere"
   - Organization Identifier: "com.insightsphere"
   - Interface: SwiftUI
   - Save to `/Users/yululiu/Documents/InsightSphere/`
   - Then drag all `.swift` files into the project

2. **Build and run**:
   - Select target: iOS Simulator (iPhone 15 Pro recommended)
   - Press `Cmd + R` or click the Play button

---

## Current Features

### ✅ Implemented

1. **Home Screen**
   - URL input field (placeholder text ready)
   - Generate Insights button (with loading state)
   - Featured Collections grid (4 mock collections)
   - Empty state handling

2. **History Screen**
   - Empty state with icon and message
   - Ready for API integration

3. **Vault Screen**
   - Empty state with icon and message
   - Favorites limit banner (10/10 free tier)
   - Upgrade button when limit reached

4. **Settings Screen**
   - User profile section (avatar, name, email)
   - Subscription tier display
   - General settings (Language, Notifications)
   - About section (Terms, Privacy)
   - Sign out button

5. **Bottom Tab Navigation**
   - 4 tabs: Home, History, Vault, Settings
   - Active tab highlighting (Morandi Blue)
   - Smooth animations

6. **Design System**
   - Complete color palette
   - Typography system
   - Spacing constants
   - Shadow modifiers

### 🚧 TODO (Backend Integration)

1. **API Client** (not yet implemented)
   - `POST /api/insights/generate` - Generate insight from URL
   - `GET /api/sources/check?url={url}` - Check cache
   - `GET /api/insights/:id` - Get insight details
   - `GET /api/favorites` - Get user favorites
   - `POST /api/insights/:id/favorite` - Add to favorites
   - `GET /api/collections/featured` - Get featured collections

2. **Authentication** (not yet implemented)
   - Apple Sign In
   - Google OAuth
   - WeChat OAuth
   - JWT token storage in Keychain

3. **Navigation** (not yet implemented)
   - Navigate from HomeView → InsightDetailView after generation
   - Navigate from History/Vault list → InsightDetailView
   - Navigate from Collections → Collection detail view

4. **Error Handling** (not yet implemented)
   - Invalid URL error
   - Network error
   - API error (rate limit, server error)
   - Toast/alert messages

---

## Mock Data

Currently using mock data in ViewModels:

### Collections (HomeViewModel)
- AI & Machine Learning (24 insights)
- Product Management (18 insights)
- Startup Stories (32 insights)
- Design Thinking (15 insights)

### User Profile (SettingsViewModel)
- Name: "Guest User"
- Email: "guest@insightsphere.app"
- Subscription: "free"

---

## Next Steps

### Phase 1: Backend Setup
1. Create Node.js/TypeScript backend
2. Set up Supabase PostgreSQL database
3. Implement authentication endpoints
4. Implement insight generation pipeline

### Phase 2: API Integration
1. Create `APIClient.swift` service
2. Create `AuthService.swift` with Keychain
3. Implement async/await API calls in ViewModels
4. Handle loading states and errors

### Phase 3: Navigation
1. Set up NavigationPath for programmatic navigation
2. Implement deep linking (for shared insights)
3. Add authentication flow (login/signup screens)

### Phase 4: Testing & Polish
1. Add unit tests for ViewModels
2. Add UI tests for critical flows
3. Optimize performance (lazy loading, caching)
4. Add analytics tracking

---

## Design Reference

All design decisions are based on [samplepages/*](../Samplepages/) HTML files:
- `1welcome.html` - Onboarding flow
- `4mainpage.html` - Home layout and bottom navigation
- `5insights.html` - Progressive disclosure pattern
- `7workspace.html` - Favorites list design

---

## Questions?

Refer to:
- [CLAUDE.md](../CLAUDE.md) - Complete project context
- [PRD.md](../PRD.md) - Product requirements
- [PROJECT_ROADMAP.md](../PROJECT_ROADMAP.md) - Development phases
