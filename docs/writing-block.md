# AI DEVELOPMENT PLAN
## Fitness Training Platform — Web + iOS + Android + PDF

**Project type:** Fitness SaaS / Digital Training Platform  
**Platforms:** Web, iOS, Android  
**Business model:** Individual training plan purchases + Premium subscription  
**Training content:** Pre-made programs created and managed by the platform owner

---

# 1. AI MODEL RESPONSIBILITIES

## Primary development models

| AI Model | Responsibility | Usage |
|---|---|---|
| Claude Opus | System architect, complex engineering | Critical tasks |
| Grok 4.7 | Main implementation developer | Majority of coding |
| Claude Sonnet | UI development and feature implementation | Regular coding |
| GPT | Code review, logic validation, testing | Independent verification |
| Gemini Pro | Large documentation analysis, research | Occasional |

### Model assignment rules

**Claude Opus**
- System architecture
- Database architecture
- Authentication and authorization
- Payment architecture
- Subscription and entitlement logic
- Garmin and Polar integrations
- Complex backend issues
- Security-sensitive implementation
- Major refactoring

**Grok 4.7**
- Website development
- Mobile application development
- UI components
- Admin dashboard
- PDF generation implementation
- Training interfaces
- Timers
- Workout history
- API implementation
- Routine bug fixes

**Claude Sonnet**
- UI polishing
- Responsive design
- Component development
- Animations
- Form implementation
- Smaller features
- Documentation

**GPT**
- Independent code reviews
- Test case generation
- Business logic verification
- Database query review
- Security review assistance
- Edge-case analysis
- Regression testing assistance

**Gemini Pro**
- Analyze Garmin and Polar documentation
- Research third-party APIs
- Analyze large technical documentation
- Compare alternative implementation approaches

Important: Model assignments are recommendations, not hard dependencies. A model must follow the project architecture and existing conventions regardless of who implemented the previous feature.

---

# 2. TECHNOLOGY STACK

## Frontend — Website
- Next.js
- React
- TypeScript
- Tailwind CSS
- shadcn/ui

## Mobile application
- React Native
- Expo
- TypeScript
- Expo Router

## Backend
- Supabase
- PostgreSQL
- Supabase Auth
- Supabase Storage
- Edge Functions where appropriate

## Payments
- Stripe for website payments
- Apple In-App Purchase support where required
- Google Play Billing where required
- Server-side purchase verification

## PDF generation
- HTML/CSS templates
- Server-side PDF rendering
- PDF storage
- Secure download links

## Video
- Cloudflare Stream or Mux
- Video thumbnails
- Streaming
- Playback progress where useful

## Hosting
- Vercel
- Supabase
- Cloudflare

---

# 3. SYSTEM ARCHITECTURE

The entire platform must use one shared backend.

Components:

1. Public website
2. Customer account system
3. Admin dashboard
4. Mobile application
5. Payment system
6. Training program management
7. PDF generation engine
8. Exercise video library
9. Workout tracking
10. Polar integration
11. Garmin integration
12. Notification system

All components must communicate through documented APIs and shared database structures.

The mobile application must never independently determine whether a user has paid for premium content. Entitlements must be verified by the backend.

---

# 4. DEVELOPMENT PHASES

## PHASE 0 — PROJECT FOUNDATION

**Primary model: Claude Opus**  
**Implementation: Grok 4.7**  
**Review: GPT**

Tasks:

- Create repository structure.
- Establish coding standards.
- Configure TypeScript.
- Configure environment variables.
- Configure Supabase.
- Establish development, staging and production environments.
- Create database migration workflow.
- Configure authentication.
- Configure error logging.
- Configure automated testing.
- Establish API conventions.
- Establish security rules.
- Create architecture documentation.

Deliverables:

- Working repository
- Connected database
- Authentication foundation
- Development environment
- Architecture documentation

Acceptance criteria:

- Application runs locally.
- Database migrations work.
- Authentication works.
- Environment secrets are not exposed.
- Automated checks run successfully.

---

## PHASE 1 — DATABASE AND USER MANAGEMENT

**Architecture: Claude Opus**  
**Implementation: Grok 4.7**  
**Review: GPT**

Features:

### User accounts
- Registration
- Login
- Logout
- Password recovery
- Email verification
- User profiles
- Profile editing
- Account deletion
- GDPR data export

### Roles
- Customer
- Administrator

### Database entities

- users
- profiles
- products
- training_programs
- training_program_versions
- training_weeks
- training_sessions
- exercises
- program_exercises
- exercise_videos
- purchases
- subscriptions
- entitlements
- workout_history
- workout_exercises
- heart_rate_records
- connected_devices
- generated_pdfs
- notifications

Requirements:

- Use UUID identifiers.
- Add database indexes.
- Use foreign key constraints.
- Configure Supabase Row Level Security.
- Keep payment records separate from access permissions.
- Track entitlement expiration and revocation.
- Keep an audit trail for important administrative actions.

Acceptance criteria:

- Users can access only their own private information.
- Administrators have appropriate management permissions.
- Database migrations are reproducible.

---

## PHASE 2 — PUBLIC WEBSITE

**Primary model: Grok 4.7**  
**Architecture: Claude Opus**  
**UI review: Claude Sonnet**

### Landing page
- Professional fitness branding
- Hero section
- Main value proposition
- Featured training programs
- Benefits
- How it works
- Testimonials
- Pricing section
- FAQ
- Contact section
- Footer

### Information pages
- About
- Training methodology
- Program information
- Contact
- Privacy policy
- Terms and conditions
- Refund policy

### Training catalogue
- Available programs
- Program descriptions
- Training difficulty
- Duration
- Training frequency
- Required equipment
- Target audience
- Price
- Program preview

### Customer account
- Registration
- Login
- Profile
- Purchased programs
- Available downloads
- Purchase history
- Premium subscription status

### SEO
- Metadata
- Sitemap
- Robots.txt
- Structured data where appropriate
- Open Graph images
- Performance optimization

Acceptance criteria:

- Fully responsive website.
- Working authentication.
- Functional program catalogue.
- Search engine indexing configured.
- Customers can purchase programs.

---

## PHASE 3 — ADMIN DASHBOARD

**Primary model: Grok 4.7**  
**Architecture: Claude Opus**  
**Review: GPT**

The admin panel is a critical component. The owner must be able to manage the entire platform without changing code.

### Program management
- Create programs
- Edit programs
- Duplicate programs
- Archive programs
- Publish/unpublish programs
- Assign prices
- Configure premium access
- Manage program versions

### Training structure
- Create training weeks
- Create training days
- Add exercises
- Set exercise order
- Set sets and repetitions
- Set training duration
- Set rest periods
- Set intensity
- Add instructions
- Add video references

### Exercise library
- Add exercises
- Upload videos
- Upload thumbnails
- Add descriptions
- Categorize exercises
- Search exercises
- Reuse exercises across programs

### Customer management
- Search customers
- View purchases
- View subscriptions
- View entitlements
- Manually grant or revoke access with audit logging

### PDF management
- Generate PDF
- Preview PDF
- Publish PDF
- Regenerate PDF after program version changes
- Download PDF
- Manage PDF versions

Acceptance criteria:

- Owner can create a complete training program without developer intervention.
- Programs can be published to web and mobile.
- Program updates do not silently change historical customer purchases.

---

## PHASE 4 — PAYMENT SYSTEM AND ACCESS CONTROL

**Architecture and security: Claude Opus**  
**Implementation: Grok 4.7**  
**Independent review: GPT**

### Individual training program purchases
- Product checkout
- Payment confirmation
- Purchase history
- Payment failure handling
- Refund handling
- Receipt/invoice support as required
- Automatic entitlement creation
- Secure PDF download

### Premium subscription
- Monthly subscription
- Annual subscription
- Subscription renewal
- Cancellation
- Expiration
- Failed renewal handling
- Grace periods where applicable
- Subscription restoration

### Access control

Create a central entitlement system.

Example:

Individual purchase:
- Access to purchased program
- Access to corresponding PDF
- Access to applicable mobile training sessions

Premium subscription:
- Access to premium content
- Access to premium mobile features
- Access while subscription is active

### Important payment architecture

Website:
- Stripe Checkout
- Stripe webhooks
- Server-side payment verification

iOS:
- StoreKit / Apple In-App Purchases where required

Android:
- Google Play Billing where required

All payment providers must update the same backend entitlement system.

Never unlock premium content solely based on a client-side payment success screen.

Acceptance criteria:

- Website purchases unlock the correct mobile content.
- Mobile purchases synchronize with the website.
- Cancelled or refunded purchases are handled correctly.
- Duplicate payment notifications do not create duplicate entitlements.
- Users can restore eligible purchases.

---

## PHASE 5 — PDF TRAINING GENERATION ENGINE

**Architecture: Claude Opus**  
**Implementation: Grok 4.7**  
**Visual review: Claude Sonnet**

### PDF functionality

- Professional cover page
- Training program overview
- Training objectives
- Weekly structure
- Daily training sessions
- Exercise descriptions
- Sets and repetitions
- Rest periods
- Intensity information
- Exercise illustrations or thumbnails where licensed
- Training notes
- Progress tracking sheets
- Footer and page numbers
- Branding

### PDF templates

Create reusable templates:

1. Standard training program
2. Advanced training program
3. Running program
4. Strength program
5. Conditioning program

### PDF engine requirements

- Consistent typography
- Correct page breaks
- No overlapping elements
- Proper image scaling
- Clickable links where useful
- A4 page format
- Professional visual design

### Versioning

Every published program must have a version.

Example:

Program 001:
- Version 1.0
- Version 1.1
- Version 2.0

A customer purchase should reference a defined program version or an explicit update policy.

Acceptance criteria:

- PDF generation is reproducible.
- PDFs look consistent across programs.
- Customers can download purchased PDFs.
- Updating a program does not unintentionally rewrite old purchases.

---

## PHASE 6 — MOBILE APPLICATION

**Primary model: Grok 4.7**  
**Architecture and complex issues: Claude Opus**  
**UI: Claude Sonnet**  
**Testing review: GPT**

Platforms:
- iOS
- Android

### Onboarding
- Welcome screen
- Registration
- Login
- User profile
- Training preferences
- Purchased program synchronization

### Home dashboard
- Active training programs
- Next training session
- Weekly progress
- Recent activity
- Premium status

### Training programs
- Purchased programs
- Premium programs
- Program overview
- Weekly schedule
- Training day details
- Exercise list
- Exercise videos
- Training instructions

### Workout execution

This is one of the most important parts of the application.

Features:
- Start workout
- Pause workout
- Resume workout
- Finish workout
- Exercise-by-exercise navigation
- Set tracking
- Repetition tracking
- Weight tracking
- Rest timer
- Training duration
- Workout completion
- Save workout history

### Advanced timer

Support:
- Countdown timer
- Stopwatch
- Interval timer
- Work/rest intervals
- Multiple rounds
- Configurable cycles
- Sound notifications
- Vibration notifications
- Background timer behavior
- Lock-screen behavior where supported

### Training history
- Completed workouts
- Workout calendar
- Training duration
- Exercise performance
- Training frequency
- Personal records where applicable
- Weekly statistics
- Monthly statistics

### Exercise video library
- Video playback
- Video controls
- Exercise instructions
- Full-screen mode
- Streaming quality
- Video thumbnails

### Offline support

Consider:
- Download purchased programs
- Offline exercise instructions
- Cached videos where licensing and storage permit
- Local workout session persistence
- Synchronization when online again

Acceptance criteria:

- iOS and Android builds work.
- User authentication works.
- Training sessions can be completed.
- Workout history persists.
- Timer works reliably.
- Purchased content is synchronized.

---

## PHASE 7 — POLAR INTEGRATION

**Architecture: Claude Opus**  
**Implementation: Grok 4.7**  
**Documentation analysis: Gemini Pro**  
**Testing: GPT**

Investigate and implement Polar AccessLink.

Potential functionality:
- Connect Polar account
- OAuth authorization
- Disconnect device
- Synchronize exercises
- Import heart-rate data where available
- Display heart-rate information
- Associate training sessions with recorded activities

Requirements:
- Secure OAuth handling
- Token refresh
- Synchronization jobs
- Duplicate detection
- API failure handling
- User consent
- Data deletion

Do not assume Polar provides every desired real-time metric through its cloud API.

Acceptance criteria:

- User can connect Polar.
- Supported data is synchronized.
- Failed synchronization can be retried.
- Duplicate activities are avoided.

---

## PHASE 8 — GARMIN INTEGRATION

**Architecture: Claude Opus**  
**Implementation: Grok 4.7**  
**Documentation analysis: Gemini Pro**  
**Testing: GPT**

Investigate Garmin Health API and Garmin developer program requirements.

Potential functionality:
- Connect Garmin account
- Import supported activities
- Import heart-rate information
- Synchronize training information
- Display supported metrics
- Associate activities with training sessions

Requirements:
- Garmin developer approval where required
- OAuth
- Secure token handling
- Webhook processing
- Duplicate detection
- Synchronization retry
- Data deletion

Important:
Garmin integration depends on approved developer access and API permissions. Treat it as a separate project milestone rather than assuming it will work immediately.

Acceptance criteria:

- Approved integration is operational.
- User data synchronizes correctly.
- Integration failures are handled gracefully.

---

## PHASE 9 — PREMIUM SUBSCRIPTION EXPERIENCE

**Primary model: Grok 4.7**  
**Architecture: Claude Opus**  
**Review: GPT**

### Premium features

- Premium program catalogue
- Exclusive training programs
- Advanced workout statistics
- Advanced training history
- Premium training features
- Additional exercise videos
- Exclusive training content

### Subscription screens
- Pricing
- Monthly plan
- Annual plan
- Premium benefits
- Purchase
- Restore purchase
- Cancellation information
- Subscription status

### Access rules

The backend must be the single source of truth for subscription status.

Premium expiration must automatically remove subscription-dependent access, while individual purchases remain accessible according to their purchase terms.

---

## PHASE 10 — NOTIFICATIONS

**Implementation: Grok 4.7**  
**Architecture review: Claude Opus**

Features:
- Training reminders
- Scheduled workout notifications
- Subscription renewal notifications
- Payment failure notifications
- New program announcements
- Important account notifications

Support:
- Push notifications
- Email notifications
- User notification preferences

Respect operating system permissions and user consent.

---

## PHASE 11 — TESTING AND SECURITY

**Primary reviewer: GPT**  
**Complex security issues: Claude Opus**  
**Implementation: Grok 4.7**

### Functional testing
- Registration
- Login
- Purchases
- Subscriptions
- PDF downloads
- Program access
- Workout sessions
- Timers
- Workout history
- Polar synchronization
- Garmin synchronization

### Security testing
- Authentication
- Authorization
- Database access policies
- API validation
- Payment webhook verification
- Secure file downloads
- Rate limiting
- Secrets management
- Input validation

### Mobile testing
- iOS devices
- Android devices
- Different screen sizes
- Background timer behavior
- Network interruption
- Offline synchronization
- App restart during workout

### Payment testing
- Successful payment
- Failed payment
- Refund
- Cancellation
- Renewal
- Duplicate webhook
- Expired subscription
- Cross-platform entitlement synchronization

### Performance
- Website loading
- API response times
- Video playback
- Database query performance
- PDF generation time

Acceptance criteria:

- Critical workflows pass automated tests.
- No unresolved critical security issues.
- Payments are verified server-side.
- Data isolation is verified.
- Real-device testing is completed.

---

## PHASE 12 — LAUNCH

**Planning: Claude Opus**  
**Implementation: Grok 4.7**  
**Final review: GPT**

### Website
- Production domain
- SSL
- SEO
- Analytics
- Cookie consent
- Privacy policy
- Terms and conditions

### iOS
- Apple Developer account
- App Store Connect
- App signing
- Store listing
- Screenshots
- Privacy declarations
- App review

### Android
- Google Play Console
- App signing
- Store listing
- Screenshots
- Data safety declarations
- App review

### Infrastructure
- Production database
- Backups
- Monitoring
- Error tracking
- Logging
- Recovery procedures

### Final launch requirements
- Website operational
- Payments operational
- PDFs operational
- iOS app approved
- Android app approved
- Customer support operational
- Legal documentation available

---

# 5. DEVELOPMENT PRIORITY

Build in this order:

| Priority | Feature | AI Model |
|---|---|---|
| P0 | Architecture | Claude Opus |
| P0 | Database | Claude Opus + Grok |
| P0 | Authentication | Claude Opus + Grok |
| P1 | Website | Grok 4.7 |
| P1 | Admin dashboard | Grok 4.7 |
| P1 | Training program management | Grok 4.7 |
| P1 | PDF engine | Grok 4.7 |
| P1 | Individual purchases | Opus + Grok |
| P1 | Premium subscription | Opus + Grok |
| P2 | Mobile application | Grok 4.7 |
| P2 | Training execution | Grok 4.7 |
| P2 | Advanced timer | Grok 4.7 |
| P2 | Workout history | Grok 4.7 |
| P3 | Polar integration | Opus + Grok |
| P3 | Garmin integration | Opus + Grok |
| P3 | Advanced analytics | Grok 4.7 |
| P3 | Final security review | GPT + Opus |

P0 = foundation  
P1 = first commercial release  
P2 = mobile product release  
P3 = advanced ecosystem

---

# 6. IMPORTANT RULES FOR CURSOR AI

1. Never implement an entire phase in one prompt.
2. Break every phase into small, independently testable tasks.
3. Read existing architecture documentation before changing code.
4. Never modify database structure without creating a migration.
5. Never hardcode payment or subscription states.
6. Never expose API secrets in frontend or mobile code.
7. Never bypass Row Level Security.
8. Never invent external API capabilities.
9. Never assume a feature works without tests.
10. Update documentation after architectural changes.
11. Keep web and mobile business logic consistent.
12. Use Git commits after each completed milestone.
13. Never overwrite published training program versions unintentionally.
14. Always verify payment webhooks and external purchase notifications.
15. Do not mark a feature completed until its acceptance criteria pass.

---

# 7. FINAL DEVELOPMENT STRATEGY

Recommended allocation of AI work:

- Claude Opus: 20% — architecture and complex engineering.
- Grok 4.7: 55% — implementation.
- Claude Sonnet: 15% — UI and refinement.
- GPT: 10% — testing and review.

These percentages represent an approximate allocation of development tasks, not guaranteed model performance or token usage.

**Main objective:**

Build one integrated fitness platform where:

1. Customers discover training programs on the website.
2. Customers purchase individual programs or premium subscriptions.
3. Customers receive access to purchased content in the mobile application.
4. Customers can download professionally designed training PDFs.
5. Customers execute training sessions with exercise videos and advanced timers.
6. The system tracks their training history.
7. Polar and Garmin provide supported training and heart-rate data.
8. The administrator manages all programs, exercises, videos, prices and content through one dashboard.

**The backend is the heart of the system. Web, mobile and PDF generation are different interfaces to the same training platform.**