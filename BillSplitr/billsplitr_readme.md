# BillSplitr – Akıllı Fatura ve Harcama Paylaşım Uygulaması

## 📱 Proje Genel Bakış

**BillSplitr**, ev arkadaşları, sevgililer veya arkadaş grupları arasındaki ortak harcamaları kolayca takip eden ve dengeleyen modern bir Swift UI uygulamasıdır. Uygulama, kimin kime ne kadar borcu olduğunu otomatik hesaplar ve karmaşık fatura paylaşımlarını basit hale getirir.

### 🎯 Temel Özellikler
- Çoklu grup yönetimi (ev arkadaşları, seyahat grupları, aile vb.)
- Akıllı harcama bölme algoritması
- Fatura fotoğrafından OCR ile otomatik tutar tanıma
- Gerçek zamanlı borç-alacak dengesi
- Detaylı harcama raporları ve grafikler
- Supabase entegrasyonu ile bulut senkronizasyonu
- Push notification hatırlatmaları
- Çoklu para birimi desteği
- Dark/Light mode tam desteği

---

## 🎨 UI/UX Tasarım İlkeleri

### Renk Paleti
**Light Mode:**
- Primary: `#5B7FFF` (Canlı Mavi)
- Secondary: `#7C3AED` (Mor)
- Success: `#10B981` (Yeşil)
- Warning: `#F59E0B` (Turuncu)
- Error: `#EF4444` (Kırmızı)
- Background: `#F9FAFB` (Açık Gri)
- Card Background: `#FFFFFF`
- Text Primary: `#1F2937`
- Text Secondary: `#6B7280`

**Dark Mode:**
- Primary: `#6B8AFF` (Açık Mavi)
- Secondary: `#9061F9` (Açık Mor)
- Success: `#34D399` (Açık Yeşil)
- Warning: `#FBBF24` (Açık Turuncu)
- Error: `#F87171` (Açık Kırmızı)
- Background: `#0F172A` (Koyu Lacivert)
- Card Background: `#1E293B`
- Text Primary: `#F1F5F9`
- Text Secondary: `#94A3B8`

### Tipografi
- **Başlıklar (H1):** SF Pro Display - Bold, 28-32pt
- **Alt Başlıklar (H2):** SF Pro Display - Semibold, 20-24pt
- **Gövde Metni:** SF Pro Text - Regular, 16-17pt
- **Küçük Metin:** SF Pro Text - Regular, 14pt
- **Buton Metni:** SF Pro Text - Semibold, 16pt

### İkon Sistemi
- SF Symbols kullanılmalı (iOS 17+ uyumlu)
- İkon boyutları: 20pt (küçük), 24pt (normal), 32pt (büyük)
- Kullanılacak temel ikonlar:
  - `person.2.fill` (Grup)
  - `dollarsign.circle.fill` (Harcama)
  - `chart.bar.fill` (Raporlar)
  - `camera.fill` (Fatura tarama)
  - `bell.fill` (Bildirimler)
  - `creditcard.fill` (Ödeme)

### Animasyonlar
- Sayfa geçişleri: `.transition(.slide)` + `.animation(.spring(response: 0.35, dampingFraction: 0.8))`
- Buton tap efekti: Scale animasyonu (0.95)
- Kart hover: Subtle shadow ve scale artışı
- Liste öğeleri: Stagger animasyonlu giriş (her öğe 0.05s gecikme ile)
- Loading states: Smooth skeleton shimmer efekti

---

## 🏗️ Mimari Yapı

### MVVM (Model-View-ViewModel) Pattern
```
BillSplitr/
├── App/
│   ├── BillSplitrApp.swift
│   └── AppDelegate.swift
├── Models/
│   ├── User.swift
│   ├── Group.swift
│   ├── Expense.swift
│   ├── Split.swift
│   └── Settlement.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── GroupViewModel.swift
│   ├── ExpenseViewModel.swift
│   └── ProfileViewModel.swift
├── Views/
│   ├── Authentication/
│   │   ├── OnboardingView.swift
│   │   ├── LoginView.swift
│   │   └── SignUpView.swift
│   ├── Main/
│   │   ├── MainTabView.swift
│   │   ├── HomeView.swift
│   │   ├── GroupsView.swift
│   │   ├── ActivityView.swift
│   │   └── ProfileView.swift
│   ├── Group/
│   │   ├── GroupDetailView.swift
│   │   ├── CreateGroupView.swift
│   │   └── GroupSettingsView.swift
│   ├── Expense/
│   │   ├── AddExpenseView.swift
│   │   ├── ExpenseDetailView.swift
│   │   └── ScanReceiptView.swift
│   └── Components/
│       ├── CustomButton.swift
│       ├── ExpenseCard.swift
│       ├── BalanceCard.swift
│       └── ChartView.swift
├── Services/
│   ├── SupabaseService.swift
│   ├── OCRService.swift
│   ├── NotificationService.swift
│   └── CurrencyService.swift
├── Utils/
│   ├── Extensions/
│   ├── Constants.swift
│   └── Helpers.swift
└── Resources/
    ├── Assets.xcassets
    └── Info.plist
```

---

## 🗄️ Supabase Veritabanı Şeması

### SQL Tablolar (Aşağıdaki kodları Supabase SQL Editor'de çalıştırın)

```sql
-- Users tablosu
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    full_name TEXT NOT NULL,
    avatar_url TEXT,
    phone_number TEXT,
    preferred_currency TEXT DEFAULT 'USD',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Groups tablosu
CREATE TABLE groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    icon TEXT DEFAULT '🏠',
    color TEXT DEFAULT '#5B7FFF',
    created_by UUID REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Group members (many-to-many)
CREATE TABLE group_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    role TEXT DEFAULT 'member', -- 'admin' veya 'member'
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(group_id, user_id)
);

-- Expenses tablosu
CREATE TABLE expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
    paid_by UUID REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    currency TEXT DEFAULT 'USD',
    description TEXT NOT NULL,
    category TEXT, -- 'food', 'transport', 'utilities', 'entertainment', 'other'
    receipt_url TEXT,
    expense_date DATE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Expense splits (her harcamanın kimlere nasıl bölüneceği)
CREATE TABLE expense_splits (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expense_id UUID REFERENCES expenses(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    share_amount DECIMAL(10, 2) NOT NULL,
    is_settled BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Settlements (ödeme kayıtları)
CREATE TABLE settlements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    group_id UUID REFERENCES groups(id) ON DELETE CASCADE,
    payer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    payee_id UUID REFERENCES users(id) ON DELETE CASCADE,
    amount DECIMAL(10, 2) NOT NULL,
    currency TEXT DEFAULT 'USD',
    settlement_date DATE NOT NULL,
    note TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- İndeksler (performans için)
CREATE INDEX idx_group_members_group ON group_members(group_id);
CREATE INDEX idx_group_members_user ON group_members(user_id);
CREATE INDEX idx_expenses_group ON expenses(group_id);
CREATE INDEX idx_expense_splits_expense ON expense_splits(expense_id);
CREATE INDEX idx_settlements_group ON settlements(group_id);

-- Row Level Security (RLS) Policies
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE expense_splits ENABLE ROW LEVEL SECURITY;
ALTER TABLE settlements ENABLE ROW LEVEL SECURITY;

-- Kullanıcılar sadece kendi verilerini görebilir
CREATE POLICY "Users can view own data" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own data" ON users
    FOR UPDATE USING (auth.uid() = id);

-- Grup üyeleri kendi gruplarını görebilir
CREATE POLICY "Members can view their groups" ON groups
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM group_members
            WHERE group_members.group_id = groups.id
            AND group_members.user_id = auth.uid()
        )
    );

-- Diğer tablolar için benzer policies eklenmelidir...
```

### Supabase Storage Buckets
```sql
-- Fatura fotoğrafları için bucket
INSERT INTO storage.buckets (id, name, public) VALUES ('receipts', 'receipts', false);
INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', true);
```

---

## 📋 ADIM ADIM UYGULAMA GELİŞTİRME TO-DO LİSTESİ

### ✅ PHASE 1: Proje Kurulumu ve Temel Yapı (1-2 saat)

#### 1.1. Xcode Projesi Oluşturma
- [ ] Xcode'da yeni SwiftUI projesi oluştur (iOS 17.0+)
- [ ] Proje adı: **BillSplitr**
- [ ] Bundle Identifier: `com.yourcompany.billsplitr`
- [ ] Minimum iOS version: 17.0

#### 1.2. Dependency'ler (Swift Package Manager)
- [ ] Supabase Swift SDK ekle: `https://github.com/supabase/supabase-swift.git`
- [ ] Charts framework ekle (built-in iOS 16+)
- [ ] Vision framework (OCR için)

#### 1.3. Klasör Yapısını Oluştur
- [ ] Yukarıdaki mimari yapıya göre tüm klasörleri oluştur
- [ ] Assets.xcassets içine AppIcon ve Color Sets ekle

#### 1.4. Constants Dosyası
```swift
// Utils/Constants.swift
struct K {
    struct Supabase {
        static let url = "YOUR_SUPABASE_URL"
        static let anonKey = "YOUR_SUPABASE_ANON_KEY"
    }
    
    struct Colors {
        // ColorSets referansları
    }
    
    struct Animations {
        static let springResponse: Double = 0.35
        static let springDamping: Double = 0.8
    }
}
```

---

### ✅ PHASE 2: Data Models (2-3 saat)

#### 2.1. User Model
```swift
// Models/User.swift
struct User: Identifiable, Codable {
    let id: UUID
    var email: String
    var fullName: String
    var avatarUrl: String?
    var phoneNumber: String?
    var preferredCurrency: String
    let createdAt: Date
    var updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, email
        case fullName = "full_name"
        case avatarUrl = "avatar_url"
        case phoneNumber = "phone_number"
        case preferredCurrency = "preferred_currency"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
```

#### 2.2. Group Model
```swift
// Models/Group.swift
struct Group: Identifiable, Codable {
    let id: UUID
    var name: String
    var description: String?
    var icon: String
    var color: String
    let createdBy: UUID
    let createdAt: Date
    var updatedAt: Date
    
    // Computed properties
    var members: [User]? // ViewModel'den yüklenecek
    var totalBalance: Double? // ViewModel'den hesaplanacak
}
```

#### 2.3. Expense Model
```swift
// Models/Expense.swift
struct Expense: Identifiable, Codable {
    let id: UUID
    let groupId: UUID
    let paidBy: UUID
    var amount: Double
    var currency: String
    var description: String
    var category: ExpenseCategory
    var receiptUrl: String?
    var expenseDate: Date
    let createdAt: Date
    var updatedAt: Date
    
    // Relations
    var splits: [ExpenseSplit]?
    var paidByUser: User?
}

enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "🍔 Yemek"
    case transport = "🚗 Ulaşım"
    case utilities = "💡 Faturalar"
    case entertainment = "🎬 Eğlence"
    case shopping = "🛍️ Alışveriş"
    case other = "📦 Diğer"
}
```

#### 2.4. ExpenseSplit Model
```swift
// Models/Split.swift
struct ExpenseSplit: Identifiable, Codable {
    let id: UUID
    let expenseId: UUID
    let userId: UUID
    var shareAmount: Double
    var isSettled: Bool
    let createdAt: Date
    
    // Relations
    var user: User?
}
```

#### 2.5. Settlement Model
```swift
// Models/Settlement.swift
struct Settlement: Identifiable, Codable {
    let id: UUID
    let groupId: UUID
    let payerId: UUID
    let payeeId: UUID
    var amount: Double
    var currency: String
    var settlementDate: Date
    var note: String?
    let createdAt: Date
    
    // Relations
    var payer: User?
    var payee: User?
}
```

---

### ✅ PHASE 3: Supabase Service Layer (3-4 saat)

#### 3.1. SupabaseService Base Setup
```swift
// Services/SupabaseService.swift
import Supabase

class SupabaseService {
    static let shared = SupabaseService()
    
    let client: SupabaseClient
    
    private init() {
        client = SupabaseClient(
            supabaseURL: URL(string: K.Supabase.url)!,
            supabaseKey: K.Supabase.anonKey
        )
    }
}
```

#### 3.2. Authentication Methods
- [ ] `signUp(email:password:fullName:) async throws -> User`
- [ ] `signIn(email:password:) async throws -> User`
- [ ] `signOut() async throws`
- [ ] `getCurrentUser() async throws -> User?`
- [ ] `updateProfile(user:) async throws -> User`

#### 3.3. Group Methods
- [ ] `createGroup(name:description:icon:color:) async throws -> Group`
- [ ] `fetchUserGroups() async throws -> [Group]`
- [ ] `fetchGroupDetails(id:) async throws -> Group`
- [ ] `addMemberToGroup(groupId:userId:) async throws`
- [ ] `removeMemberFromGroup(groupId:userId:) async throws`
- [ ] `deleteGroup(id:) async throws`

#### 3.4. Expense Methods
- [ ] `createExpense(expense:splits:) async throws -> Expense`
- [ ] `fetchGroupExpenses(groupId:) async throws -> [Expense]`
- [ ] `updateExpense(expense:) async throws -> Expense`
- [ ] `deleteExpense(id:) async throws`
- [ ] `fetchExpenseDetails(id:) async throws -> Expense`

#### 3.5. Settlement Methods
- [ ] `createSettlement(settlement:) async throws -> Settlement`
- [ ] `fetchGroupSettlements(groupId:) async throws -> [Settlement]`
- [ ] `calculateBalances(groupId:) async throws -> [UUID: Double]`

#### 3.6. Storage Methods (Fatura fotoğrafları için)
- [ ] `uploadReceipt(image:) async throws -> String` (URL döndürür)
- [ ] `deleteReceipt(url:) async throws`
- [ ] `uploadAvatar(image:) async throws -> String`

---

### ✅ PHASE 4: OCR Service (2-3 saat)

#### 4.1. OCRService Setup
```swift
// Services/OCRService.swift
import Vision
import UIKit

class OCRService {
    static let shared = OCRService()
    
    func extractTextFromImage(_ image: UIImage) async throws -> String {
        // Vision framework kullanarak metin çıkarma
        // VNRecognizeTextRequest implementation
    }
    
    func extractAmountFromText(_ text: String) -> Double? {
        // Regex ile tutar bulma
        // Örnek patterns:
        // "TOPLAM: 125.50 TL"
        // "Total: $45.99"
        // "TOTAL AMOUNT 89,75 €"
    }
    
    func smartExtractExpenseDetails(from image: UIImage) async throws -> (amount: Double, description: String?) {
        // Kombine mantık: hem metin çıkar hem parse et
    }
}
```

---

### ✅ PHASE 5: Authentication UI (4-5 saat)

#### 5.1. Onboarding View Design
**🔍 İLK OLARAK:** Modern login/onboarding tasarımları için web araması yap ve ilham al.

**Tasarım Özellikleri:**
- 3 sayfalık onboarding slider
- Lottie animasyonlar veya SF Symbols ile animated iconlar
- Glassmorphism arka plan efektleri
- Page control indicator (dots)
- "Skip" ve "Next" butonları
- Son sayfada "Get Started" butonu

**Sayfa İçerikleri:**
1. **Sayfa 1:** "Harcamalarınızı kolayca paylaşın" (İkon: dollarsign.circle.fill)
2. **Sayfa 2:** "Otomatik borç hesaplama" (İkon: chart.bar.fill)
3. **Sayfa 3:** "Fatura fotoğrafı ile hızlı ekleme" (İkon: camera.fill)

```swift
// Views/Authentication/OnboardingView.swift
struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    
    var body: some View {
        TabView(selection: $currentPage) {
            // 3 onboarding page
        }
        .tabViewStyle(.page)
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }
}
```

#### 5.2. Login View Design
**🔍 ARAŞTIRMA:** "Modern animated login screen SwiftUI 2025" için web araması yap.

**Tasarım Özellikleri:**
- Gradient veya glassmorphism arka plan
- Animated logo (pulse veya rotate efekti)
- Floating label text fields
- Custom rounded buttons (shadow + hover efekti)
- "Forgot Password?" ve "Sign Up" linkleri
- Social login buttons (opsiyonel: Apple, Google)
- Keyboard dismiss on tap
- Form validation ile real-time error gösterimi

```swift
// Views/Authentication/LoginView.swift
struct LoginView: View {
    @StateObject private var viewModel = AuthViewModel()
    @State private var email = ""
    @State private var password = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        ZStack {
            // Gradient background
            // Logo with animation
            // Login form
            // Error messages
            // Navigation links
        }
    }
}
```

#### 5.3. SignUp View
- LoginView'e benzer tasarım
- Ek alanlar: Full Name, Phone (optional), Password Confirmation
- Password strength indicator
- Terms & Privacy policy checkbox

#### 5.4. AuthViewModel
```swift
// ViewModels/AuthViewModel.swift
@MainActor
class AuthViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func signIn(email: String, password: String) async {
        // Implementation
    }
    
    func signUp(email: String, password: String, fullName: String) async {
        // Implementation
    }
    
    func signOut() async {
        // Implementation
    }
}
```

---

### ✅ PHASE 6: Main Tab View & Home Screen (5-6 saat)

#### 6.1. MainTabView
```swift
// Views/Main/MainTabView.swift
struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            GroupsView()
                .tabItem {
                    Label("Gruplar", systemImage: "person.2.fill")
                }
                .tag(1)
            
            ActivityView()
                .tabItem {
                    Label("Aktivite", systemImage: "clock.fill")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: "person.circle.fill")
                }
                .tag(3)
        }
        .accentColor(Color("Primary"))
    }
}
```

#### 6.2. HomeView Design
**Bileşenler:**
1. **Header Section:**
   - Kullanıcı karşılama mesajı ("Merhaba, [Ad]!")
   - Toplam bakiye özeti (kırmızı/yeşil indicator ile)
   - Date picker (harcama filtresi için)

2. **Balance Overview Card (Glassmorphism):**
   - "Alacaklarınız" ve "Borçlarınız" özeti
   - Circular progress indicator veya ring chart
   - "Tümünü Gör" butonu

3. **Recent Expenses Section:**
   - Son 5 harcama listesi (card-based)
   - Her card: İkon, açıklama, tutar, tarih, kişi
   - Swipe-to-settle gesture (borç ödeme için)
   - "Tüm Harcamalar" butonu

4. **Quick Actions (Floating Action Buttons):**
   - Add Expense (primary button - center)
   - Scan Receipt (secondary button)
   - Settle Up (secondary button)

```swift
// Views/Main/HomeView.swift
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showAddExpense = false
    @State private var showScanReceipt = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    balanceOverviewCard
                    recentExpensesSection
                }
                .padding()
            }
            .background(Color("Background"))
            .navigationTitle("BillSplitr")
            .toolbar {
                // Profile button
            }
            .overlay(alignment: .bottomTrailing) {
                floatingActionButtons
            }
        }
    }
}
```

---

### ✅ PHASE 7: Groups Management (6-7 saat)

#### 7.1. GroupsView (Grid Layout)
- Grid collection (LazyVGrid 2 columns)
- Her group card: İkon, ad, üye sayısı, toplam bakiye
- "+" butonu (CreateGroupView'a navigate)
- Card tap → GroupDetailView'a navigate

#### 7.2. CreateGroupView (Sheet Modal)
**Form Fields:**
- Group Name (TextField)
- Description (TextEditor)
- Icon Picker (Grid of emojis: 🏠🏖️🎉🍕✈️💼 vb.)
- Color Picker (Preset color palette)
- Add Members (Search & Select)
- Create Button (disabled until name filled)

**Animasyon:** Form fields tek tek appear animation ile (stagger)

#### 7.3. GroupDetailView
**Sections:**
1. **Header:**
   - Group icon (büyük, animated)
   - Group name & description
   - Edit button (admin için)

2. **Members List:**
   - Avatar + name + individual balance
   - Color-coded indicators (kırmızı/yeşil/gri)
   - Swipe-to-remove (admin için)
   - "Add Member" button

3. **Expenses Tab:**
   - Grup içindeki tüm harcamalar
   - Filter options (date, category, person)
   - Sorting options

4. **Balances Tab:**
   - Kim kime ne kadar borçlu (chart)
   - "Settle All" butonu
   - Individual settle buttons

5. **Statistics Tab:**
   - Aylık harcama grafiği (bar chart)
   - Kategori bazlı pie chart
   - En çok harcayan kişi ranking

#### 7.4. GroupViewModel
```swift
@MainActor
class GroupViewModel: ObservableObject {
    @Published var groups: [Group] = []
    @Published var selectedGroup: Group?
    @Published var groupExpenses: [Expense] = []
    @Published var groupBalances: [UUID: Double] = [:]
    @Published var isLoading = false
    
    func fetchGroups() async { }
    func createGroup(_ group: Group, memberIds: [UUID]) async { }
    func fetchGroupDetails(id: UUID) async { }
    func calculateGroupBalances(groupId: UUID) async { }
    func settleBalance(groupId: UUID, payerId: UUID, payeeId: UUID, amount: Double) async { }
}
```

---

### ✅ PHASE 8: Expense Management (6-7 saat)

#### 8.1. AddExpenseView (Sheet Modal)
**Form Design (Multi-Step):**

**Step 1: Basic Info**
- Amount TextField (large, centered, formatted)
- Currency picker (sheet modal)
- Description TextField
- Category Selector (horizontal scroll of category cards)

**Step 2: Split Options**
- "Bölme Tipi" Picker:
  - Eşit bölme
  - Yüzde bazlı
  - Özel tutarlar
  - Tam tutar (tek kişi)
- Member checkboxes (multi-select)
- Split preview (her kişinin payı)

**Step 3: Additional Details**
- Date picker
- Receipt photo (optional)
- Notes TextField (optional)

**Step 4: Confirm**
- Summary card (glassmorphism)
- "Add Expense" butonu (animated)

#### 8.2. ScanReceiptView
**Camera Interface:**
- Full-screen camera view
- Overlay frame (guide user)
- Capture button (animated)
- Flash toggle
- Gallery picker button

**After Capture:**
- Preview image
- "Analyzing..." loading state (shimmer efekti)
- OCR sonuçları göster (amount, description)
- "Edit" ve "Use" butonları
- "Retake" butonu

```swift
// Views/Expense/ScanReceiptView.swift
struct ScanReceiptView: View {
    @StateObject private var viewModel = ScanReceiptViewModel()
    @State private var capturedImage: UIImage?
    @State private var showCamera = true
    
    var body: some View {
        ZStack {
            if showCamera {
                CameraView(capturedImage: $capturedImage, showCamera: $showCamera)
            } else if let image = capturedImage {
                ReceiptAnalysisView(image: image, viewModel: viewModel)
            }
        }
    }
}
```

#### 8.3. ExpenseDetailView
- Expense bilgileri (card-based layout)
- Receipt preview (zoomable)
- Split breakdown (list)
- Comments section (opsiyonel)
- Edit/Delete buttons (creator için)
- "Mark as Settled" butonu

#### 8.4. ExpenseViewModel
```swift
@MainActor
class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var isLoading = false
    @Published var selectedExpense: Expense?
    
    func createExpense(
        groupId: UUID,
        amount: Double,
        description: String,
        category: ExpenseCategory,
        paidBy: UUID,
        splits: [ExpenseSplit],
        receiptImage: UIImage?
    ) async { }
    
    func fetchExpenses(groupId: UUID) async { }
    func updateExpense(_ expense: Expense) async { }
    func deleteExpense(id: UUID) async { }
}
```

---

### ✅ PHASE 9: Activity & Notifications (3-4 saat)

#### 9.1. ActivityView
**Timeline Design:**
- Chronological activity feed (newest first)
- Activity types:
  - Yeni harcama eklendi
  - Borç ödendi
  - Yeni üye eklendi
  - Grup oluşturuldu
- Her activity card: İkon, açıklama, zaman damgası, ilgili kişiler
- Group by date (Bugün, Dün, Bu Hafta, vb.)
- Pull-to-refresh
- Infinite scroll (pagination)

**Activity Item Design:**
- Left: Circular icon (colored background)
- Center: Description text (bold names)
- Right: Time ago + amount (if applicable)
- Tap → Detail view'a navigate

```swift
// Views/Main/ActivityView.swift
struct ActivityView: View {
    @StateObject private var viewModel = ActivityViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.groupedActivities.keys.sorted(by: >), id: \.self) { date in
                    Section(header: Text(date.formatted(date: .complete, time: .omitted))) {
                        ForEach(viewModel.groupedActivities[date] ?? []) { activity in
                            ActivityRowView(activity: activity)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Aktivite")
            .refreshable {
                await viewModel.refreshActivities()
            }
        }
    }
}
```

#### 9.2. NotificationService
```swift
// Services/NotificationService.swift
import UserNotifications

class NotificationService {
    static let shared = NotificationService()
    
    func requestAuthorization() async throws -> Bool {
        // UNUserNotificationCenter authorization
    }
    
    func schedulePaymentReminder(for expense: Expense, to user: User) async throws {
        // "X kişiye Y TL borcunuz var" hatırlatması
    }
    
    func sendGroupInviteNotification(to user: User, group: Group) async throws {
        // Grup daveti bildirimi
    }
    
    func scheduleMonthlyReport() async throws {
        // Aylık harcama özeti
    }
}
```

---

### ✅ PHASE 10: Profile & Settings (3-4 saat)

#### 10.1. ProfileView
**Sections:**

1. **Header Card (Glassmorphism):**
   - Avatar (editable - tap to change)
   - Name & Email
   - "Edit Profile" button

2. **Statistics Summary:**
   - Toplam harcama (bu ay)
   - Aktif grup sayısı
   - Toplam borç/alacak

3. **Settings List:**
   - 🔔 Bildirimler
   - 💳 Ödeme Yöntemleri (Premium)
   - 💰 Varsayılan Para Birimi
   - 🌙 Tema (Light/Dark/Auto)
   - 🌍 Dil
   - 🔒 Gizlilik ve Güvenlik
   - 📧 Bize Ulaşın
   - 📄 Kullanım Koşulları
   - ℹ️ Hakkında

4. **Premium Upgrade Banner:**
   - "Pro'ya Geç" butonu
   - Premium features preview

5. **Logout Button** (red, destructive style)

```swift
// Views/Main/ProfileView.swift
struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showImagePicker = false
    @State private var showEditProfile = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileHeaderCard
                    statisticsSection
                    settingsSection
                    premiumBanner
                    logoutButton
                }
                .padding()
            }
            .background(Color("Background"))
            .navigationTitle("Profil")
        }
    }
}
```

#### 10.2. EditProfileView (Sheet Modal)
- Avatar editor (zoom, crop)
- Full Name TextField
- Email (read-only)
- Phone TextField
- Preferred Currency Picker
- Save Button

#### 10.3. Settings Subviews
- **NotificationSettingsView:** Toggle switches (push, email, SMS)
- **PaymentMethodsView:** Credit card management (Premium)
- **PrivacySettingsView:** Data export, account deletion
- **AboutView:** App version, credits, licenses

---

### ✅ PHASE 11: Charts & Data Visualization (4-5 saat)

#### 11.1. Custom Chart Components

**BalanceRingChart** (Alacak/Borç dairesi):
```swift
// Views/Components/ChartView.swift
struct BalanceRingChart: View {
    let youOwe: Double
    let youAreOwed: Double
    
    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 20)
            
            // Owed ring (green)
            Circle()
                .trim(from: 0, to: owePercentage)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(), value: owePercentage)
            
            // Center text
            VStack {
                Text("Net Bakiye")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(netBalance, format: .currency(code: "TRY"))
                    .font(.title.bold())
                    .foregroundColor(netBalance >= 0 ? .green : .red)
            }
        }
        .frame(width: 200, height: 200)
    }
}
```

**CategoryPieChart** (Kategori bazlı harcamalar):
```swift
struct CategoryPieChart: View {
    let expenses: [Expense]
    
    var categoryData: [(category: ExpenseCategory, amount: Double, color: Color)] {
        // Group expenses by category and calculate totals
    }
    
    var body: some View {
        Chart(categoryData, id: \.category) { item in
            SectorMark(
                angle: .value("Amount", item.amount),
                innerRadius: .ratio(0.6),
                angularInset: 2
            )
            .foregroundStyle(item.color)
            .cornerRadius(5)
        }
        .frame(height: 300)
    }
}
```

**MonthlyBarChart** (Aylık harcama trendi):
```swift
struct MonthlyBarChart: View {
    let expenses: [Expense]
    
    var monthlyData: [(month: String, amount: Double)] {
        // Group by month and sum
    }
    
    var body: some View {
        Chart(monthlyData, id: \.month) { item in
            BarMark(
                x: .value("Month", item.month),
                y: .value("Amount", item.amount)
            )
            .foregroundStyle(
                LinearGradient(
                    colors: [Color("Primary"), Color("Secondary")],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .cornerRadius(8)
        }
        .frame(height: 250)
        .chartYAxis {
            AxisMarks(position: .leading)
        }
    }
}
```

**SpendingTrendLineChart** (Zaman içinde harcama):
```swift
struct SpendingTrendLineChart: View {
    let expenses: [Expense]
    
    var body: some View {
        Chart {
            ForEach(dailySpending, id: \.date) { item in
                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Amount", item.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(Color("Primary"))
                .lineStyle(StrokeStyle(lineWidth: 3))
                
                AreaMark(
                    x: .value("Date", item.date),
                    y: .value("Amount", item.amount)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color("Primary").opacity(0.3), Color("Primary").opacity(0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        }
        .frame(height: 250)
    }
}
```

---

### ✅ PHASE 12: Reusable UI Components (3-4 saat)

#### 12.1. CustomButton
```swift
// Views/Components/CustomButton.swift
struct CustomButton: View {
    let title: String
    let icon: String?
    let style: ButtonStyle
    let action: () -> Void
    
    enum ButtonStyle {
        case primary, secondary, destructive, outline
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(backgroundColor)
            .foregroundColor(foregroundColor)
            .cornerRadius(16)
            .shadow(color: shadowColor, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
```

#### 12.2. ExpenseCard
```swift
// Views/Components/ExpenseCard.swift
struct ExpenseCard: View {
    let expense: Expense
    let onTap: () -> Void
    let onSettle: (() -> Void)?
    
    var body: some View {
        HStack(spacing: 16) {
            // Category icon circle
            ZStack {
                Circle()
                    .fill(Color(expense.category.color).opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Text(expense.category.emoji)
                    .font(.title2)
            }
            
            // Expense info
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.description)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color("TextPrimary"))
                
                HStack(spacing: 8) {
                    Image(systemName: "person.fill")
                        .font(.caption)
                    Text(expense.paidByUser?.fullName ?? "Unknown")
                        .font(.caption)
                    
                    Spacer()
                    
                    Text(expense.expenseDate, style: .date)
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
            
            // Amount
            VStack(alignment: .trailing, spacing: 4) {
                Text(expense.amount, format: .currency(code: expense.currency))
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("Primary"))
                
                if let yourShare = expense.splits?.first(where: { $0.userId == currentUserId })?.shareAmount {
                    Text("Sen: \(yourShare, format: .currency(code: expense.currency))")
                        .font(.caption)
                        .foregroundColor(Color("TextSecondary"))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("CardBackground"))
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
        )
        .onTapGesture(perform: onTap)
        .swipeActions(edge: .trailing) {
            if let onSettle = onSettle {
                Button("Öde") {
                    onSettle()
                }
                .tint(.green)
            }
        }
    }
}
```

#### 12.3. BalanceCard
```swift
// Views/Components/BalanceCard.swift
struct BalanceCard: View {
    let title: String
    let amount: Double
    let currency: String
    let type: BalanceType
    
    enum BalanceType {
        case owe, owed, net
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: iconName)
                    .font(.title3)
                    .foregroundColor(iconColor)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundColor(Color("TextSecondary"))
                
                Spacer()
            }
            
            Text(amount, format: .currency(code: currency))
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(amountColor)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color("CardBackground"))
                
                // Glassmorphism effect
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [backgroundColor.opacity(0.3), backgroundColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        )
    }
}
```

#### 12.4. FloatingTextField
```swift
// Views/Components/FloatingTextField.swift
struct FloatingTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String?
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !text.isEmpty || isFocused {
                Text(placeholder)
                    .font(.caption)
                    .foregroundColor(Color("Primary"))
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            HStack(spacing: 12) {
                if let icon = icon {
                    Image(systemName: icon)
                        .foregroundColor(isFocused ? Color("Primary") : Color("TextSecondary"))
                }
                
                if isSecure {
                    SecureField(text.isEmpty && !isFocused ? placeholder : "", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                } else {
                    TextField(text.isEmpty && !isFocused ? placeholder : "", text: $text)
                        .focused($isFocused)
                        .keyboardType(keyboardType)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isFocused ? Color("Primary") : Color.gray.opacity(0.3), lineWidth: 2)
            )
        }
        .animation(.spring(response: 0.3), value: isFocused)
        .animation(.spring(response: 0.3), value: text.isEmpty)
    }
}
```

#### 12.5. LoadingView & EmptyStateView
```swift
// Views/Components/LoadingView.swift
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
                .tint(Color("Primary"))
            
            Text("Yükleniyor...")
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("Background"))
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 60))
                .foregroundColor(Color("TextSecondary"))
            
            Text(title)
                .font(.title2.bold())
                .foregroundColor(Color("TextPrimary"))
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(Color("TextSecondary"))
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            if let actionTitle = actionTitle, let action = action {
                CustomButton(
                    title: actionTitle,
                    icon: "plus.circle.fill",
                    style: .primary,
                    action: action
                )
                .frame(maxWidth: 250)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
```

---

### ✅ PHASE 13: Advanced Features (4-5 saat)

#### 13.1. Smart Settlement Algorithm
```swift
// Utils/SettlementAlgorithm.swift
struct SettlementTransaction {
    let from: UUID
    let to: UUID
    let amount: Double
}

class SettlementAlgorithm {
    /// Minimize the number of transactions needed to settle all debts
    static func optimizeSettlements(balances: [UUID: Double]) -> [SettlementTransaction] {
        var creditors: [(id: UUID, amount: Double)] = []
        var debtors: [(id: UUID, amount: Double)] = []
        
        // Separate creditors and debtors
        for (id, balance) in balances {
            if balance > 0.01 {
                creditors.append((id, balance))
            } else if balance < -0.01 {
                debtors.append((id, abs(balance)))
            }
        }
        
        // Sort by amount (largest first)
        creditors.sort { $0.amount > $1.amount }
        debtors.sort { $0.amount > $1.amount }
        
        var transactions: [SettlementTransaction] = []
        var i = 0, j = 0
        
        while i < creditors.count && j < debtors.count {
            let creditor = creditors[i]
            let debtor = debtors[j]
            
            let settleAmount = min(creditor.amount, debtor.amount)
            
            transactions.append(
                SettlementTransaction(
                    from: debtor.id,
                    to: creditor.id,
                    amount: settleAmount
                )
            )
            
            creditors[i].amount -= settleAmount
            debtors[j].amount -= settleAmount
            
            if creditors[i].amount < 0.01 {
                i += 1
            }
            if debtors[j].amount < 0.01 {
                j += 1
            }
        }
        
        return transactions
    }
}
```

#### 13.2. Currency Conversion Service
```swift
// Services/CurrencyService.swift
class CurrencyService {
    static let shared = CurrencyService()
    
    private let apiKey = "YOUR_EXCHANGE_RATE_API_KEY" // exchangerate-api.com
    private var cachedRates: [String: Double] = [:]
    private var lastUpdate: Date?
    
    func convert(amount: Double, from: String, to: String) async throws -> Double {
        if from == to {
            return amount
        }
        
        // Check cache
        if let rate = getCachedRate(from: from, to: to) {
            return amount * rate
        }
        
        // Fetch new rates
        let rates = try await fetchExchangeRates(base: from)
        cachedRates = rates
        lastUpdate = Date()
        
        guard let rate = rates[to] else {
            throw CurrencyError.unsupportedCurrency
        }
        
        return amount * rate
    }
    
    private func fetchExchangeRates(base: String) async throws -> [String: Double] {
        let url = URL(string: "https://api.exchangerate-api.com/v4/latest/\(base)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ExchangeRateResponse.struct, from: data)
        return response.rates
    }
}
```

#### 13.3. Export & Backup
```swift
// Services/ExportService.swift
class ExportService {
    static let shared = ExportService()
    
    /// Export group expenses to CSV
    func exportToCSV(expenses: [Expense]) async throws -> URL {
        var csvText = "Date,Description,Category,Amount,Currency,Paid By\n"
        
        for expense in expenses {
            let line = "\(expense.expenseDate),\(expense.description),\(expense.category.rawValue),\(expense.amount),\(expense.currency),\(expense.paidByUser?.fullName ?? "")\n"
            csvText.append(line)
        }
        
        let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("expenses.csv")
        try csvText.write(to: fileURL, atomically: true, encoding: .utf8)
        
        return fileURL
    }
    
    /// Export to PDF report
    func generatePDFReport(group: Group, expenses: [Expense], dateRange: ClosedRange<Date>) async throws -> URL {
        // Use PDFKit to generate formatted report
        // Include: Group info, expenses table, charts, balances
    }
}
```

#### 13.4. Recurring Expenses (Premium Feature)
```swift
// Models/RecurringExpense.swift
struct RecurringExpense: Identifiable, Codable {
    let id: UUID
    let groupId: UUID
    var amount: Double
    var description: String
    var category: ExpenseCategory
    var frequency: Frequency
    var startDate: Date
    var endDate: Date?
    var lastCreated: Date?
    
    enum Frequency: String, Codable {
        case daily, weekly, biweekly, monthly, yearly
    }
}

// Service to automatically create recurring expenses
class RecurringExpenseService {
    static let shared = RecurringExpenseService()
    
    func checkAndCreateDueExpenses() async throws {
        // Background task: Check all recurring expenses
        // Create new expense if due
        // Update lastCreated date
    }
}
```

---

### ✅ PHASE 14: Premium Features & In-App Purchase (3-4 saat)

#### 14.1. Premium Feature List
```swift
enum PremiumFeature: String, CaseIterable {
    case unlimitedGroups = "Sınırsız Grup"
    case advancedReports = "Gelişmiş Raporlar"
    case recurringExpenses = "Tekrarlayan Harcamalar"
    case bankSync = "Banka Entegrasyonu"
    case exportData = "Veri Dışa Aktarma"
    case prioritySupport = "Öncelikli Destek"
    case customThemes = "Özel Temalar"
    case multiCurrency = "Çoklu Para Birimi"
}
```

#### 14.2. PaywallView
```swift
// Views/Premium/PaywallView.swift
struct PaywallView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var storeManager = StoreManager.shared
    
    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                colors: [Color("Primary"), Color("Secondary")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 12) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                            .shadow(color: .yellow.opacity(0.5), radius: 20)
                        
                        Text("BillSplitr Pro")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Tüm özelliklerin kilidini aç")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.top, 50)
                    
                    // Features grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                        ForEach(PremiumFeature.allCases, id: \.self) { feature in
                            FeatureCardView(feature: feature)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Pricing options
                    VStack(spacing: 16) {
                        ForEach(storeManager.products) { product in
                            PricingOptionView(product: product)
                                .onTapGesture {
                                    Task {
                                        await storeManager.purchase(product)
                                    }
                                }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Legal text
                    VStack(spacing: 8) {
                        Text("Otomatik yenileme. İstediğin zaman iptal et.")
                            .font(.caption)
                        
                        HStack(spacing: 16) {
                            Button("Kullanım Koşulları") { }
                            Button("Gizlilik Politikası") { }
                            Button("Satın Alımı Geri Yükle") {
                                Task {
                                    await storeManager.restorePurchases()
                                }
                            }
                        }
                        .font(.caption)
                    }
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.bottom, 40)
                }
            }
            
            // Close button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                }
                Spacer()
            }
        }
    }
}
```

#### 14.3. StoreKit Integration
```swift
// Services/StoreManager.swift
import StoreKit

@MainActor
class StoreManager: ObservableObject {
    static let shared = StoreManager()
    
    @Published var products: [Product] = []
    @Published var purchasedProductIDs = Set<String>()
    
    private let productIDs = [
        "com.billsplitr.premium.monthly",
        "com.billsplitr.premium.yearly"
    ]
    
    init() {
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    func loadProducts() async {
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    func purchase(_ product: Product) async {
        do {
            let result = try await product.purchase()
            
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await updatePurchasedProducts()
                }
            case .userCancelled:
                break
            case .pending:
                break
            @unknown default:
                break
            }
        } catch {
            print("Purchase failed: \(error)")
        }
    }
    
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            print("Restore failed: \(error)")
        }
    }
    
    private func updatePurchasedProducts() async {
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                purchasedProductIDs.insert(transaction.productID)
            }
        }
    }
    
    var isPremium: Bool {
        !purchasedProductIDs.isEmpty
    }
}
```

---

### ✅ PHASE 15: Testing & Optimization (2-3 saat)

#### 15.1. Unit Tests
```swift
// BillSplitrTests/SettlementAlgorithmTests.swift
import XCTest
@testable import BillSplitr

class SettlementAlgorithmTests: XCTestCase {
    func testSimpleSettlement() {
        let balances: [UUID: Double] = [
            UUID(): 100,  // Alice owes 100
            UUID(): -100  // Bob is owed 100
        ]
        
        let transactions = SettlementAlgorithm.optimizeSettlements(balances: balances)
        
        XCTAssertEqual(transactions.count, 1)
        XCTAssertEqual(transactions[0].amount, 100)
    }
    
    func testComplexSettlement() {
        // Test with multiple people
        // Verify minimum number of transactions
    }
}
```

#### 15.2. Performance Optimization
- [ ] Implement lazy loading for expense lists
- [ ] Cache images with SDWebImage or similar
- [ ] Optimize Supabase queries (use indexes, limit results)
- [ ] Implement pagination for large datasets
- [ ] Use Task groups for parallel async operations
- [ ] Profile with Instruments for memory leaks

#### 15.3. Accessibility
- [ ] Add proper accessibility labels to all UI elements
- [ ] Test with VoiceOver
- [ ] Ensure sufficient color contrast (WCAG AA)
- [ ] Support Dynamic Type
- [ ] Add haptic feedback for important actions

---

### ✅ PHASE 16: Final Polish & Launch Prep (2-3 saat)

#### 16.1. Error Handling & Edge Cases
- [ ] Network error handling (offline mode)
- [ ] Empty states for all lists
- [ ] Loading states with skeleton views
- [ ] Form validation with clear error messages
- [ ] Graceful degradation for failed API calls

#### 16.2. Localization (Optional)
- [ ] Create Localizable.strings files (Turkish & English)
- [ ] Translate all UI text
- [ ] Test with different locales
- [ ] Support RTL languages if needed

#### 16.3. App Store Assets
- [ ] App Icon (1024x1024)
- [ ] Screenshots (all required sizes)
- [ ] App Preview video (optional but recommended)
- [ ] App Description & Keywords
- [ ] Privacy Policy URL
- [ ] Support URL

#### 16.4. Beta Testing
- [ ] TestFlight setup
- [ ] Invite 10-20 beta testers
- [ ] Collect feedback
- [ ] Fix critical bugs
- [ ] Iterate based on user feedback

---

## 🎯 PROJE YOL HARİTASI ÖZET

### Sprint 1 (Hafta 1)
- ✅ Proje kurulumu
- ✅ Data models
- ✅ Supabase entegrasyonu
- ✅ Authentication (Login/Signup)

### Sprint 2 (Hafta 2)
- ✅ Ana sayfa tasarımı
- ✅ Grup yönetimi
- ✅ Harcama ekleme/listeleme

### Sprint 3 (Hafta 3)
- ✅ OCR fatura tarama
- ✅ Grafik ve raporlar
- ✅ Profil ve ayarlar

### Sprint 4 (Hafta 4)
- ✅ Premium features
- ✅ Testing ve bug fixes
- ✅ Performance optimization
- ✅ App Store hazırlık

---

## 🛠️ TEKNİK GEREKSİNİMLER

### Minimum Sistem Gereksinimleri
- **iOS:** 17.0+
- **Xcode:** 15.0+
- **Swift:** 5.9+

### Gerekli Frameworks
- SwiftUI
- Combine
- Charts (iOS 16+)
- Vision (OCR için)
- StoreKit 2 (IAP için)
- UserNotifications
- PhotosUI

### Backend & Services
- **Database:** Supabase (PostgreSQL)
- **Authentication:** Supabase Auth
- **Storage:** Supabase Storage
- **Real-time:** Supabase Realtime (optional)
- **Currency API:** exchangerate-api.com

---

## 📱 EKRAN AKIŞI DİYAGRAMI

```
App Launch
    ↓
Has Seen Onboarding?
    ├─ NO → OnboardingView → LoginView/SignUpView
    └─ YES → Is Authenticated?
              ├─ NO → LoginView
              └─ YES → MainTabView
                        ├─ HomeView
                        │    ├─ Add Expense
                        │    ├─ Scan Receipt
                        │    └─ Expense Detail
                        ├─ GroupsView
                        │    ├─ Create Group
                        │    └─ Group Detail
                        │         ├─ Add Member
                        │         ├─ Expenses Tab
                        │         ├─ Balances Tab
                        │         └─ Statistics Tab
                        ├─ ActivityView
                        └─ ProfileView
                             ├─ Edit Profile
                             ├─ Settings
                             └─ Premium Paywall
```

---

## 🎨 TASARIM DETAYLARI

### Card Shadow Styles
```swift
// Subtle elevation (default cards)
.shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)

// Medium elevation (buttons, important cards)
.shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 4)

// High elevation (modals, overlays)
.shadow(color: Color.black.opacity(0.15), radius: 20, x: 0, y: 8)
```

### Corner Radius Standards
- **Small components:** 8pt (badges, tags)
- **Medium components:** 12pt (text fields, small cards)
- **Large components:** 16pt (buttons, cards)
- **Extra large:** 20pt (glassmorphism cards)
- **Full rounded:** 999pt (profile pictures, icon containers)

### Spacing Scale
- **xs:** 4pt
- **sm:** 8pt
- **md:** 16pt
- **lg:** 24pt
- **xl:** 32pt
- **2xl:** 48pt

### Animation Presets
```swift
// Quick response
.animation(.spring(response: 0.3, dampingFraction: 0.7), value: state)

// Standard interaction
.animation(.spring(response: 0.35, dampingFraction: 0.8), value: state)

// Smooth transition
.animation(.spring(response: 0.5, dampingFraction: 0.9), value: state)

// Bouncy effect
.animation(.spring(response: 0.4, dampingFraction: 0.6), value: state)
```

---

## 🔐 GÜVENLİK ÖNLEMLERİ

### Supabase Row Level Security (RLS)
```sql
-- Kullanıcılar sadece dahil oldukları grupları görebilir
CREATE POLICY "Users can only see groups they belong to"
ON groups FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM group_members
        WHERE group_members.group_id = groups.id
        AND group_members.user_id = auth.uid()
    )
);

-- Kullanıcılar sadece kendi gruplarındaki harcamaları görebilir
CREATE POLICY "Users can only see expenses in their groups"
ON expenses FOR SELECT
USING (
    EXISTS (
        SELECT 1 FROM group_members
        WHERE group_members.group_id = expenses.group_id
        AND group_members.user_id = auth.uid()
    )
);

-- Grup adminleri grup ayarlarını değiştirebilir
CREATE POLICY "Group admins can update group settings"
ON groups FOR UPDATE
USING (
    EXISTS (
        SELECT 1 FROM group_members
        WHERE group_members.group_id = groups.id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
);
```

### Client-side Security
```swift
// Keychain'de hassas verileri saklama
class KeychainService {
    static let shared = KeychainService()
    
    func save(_ value: String, for key: String) throws {
        let data = value.data(using: .utf8)!
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw KeychainError.unhandledError(status: status)
        }
    }
    
    func get(_ key: String) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                return nil
            }
            throw KeychainError.unhandledError(status: status)
        }
        
        guard let data = result as? Data else {
            throw KeychainError.invalidData
        }
        
        return String(data: data, encoding: .utf8)
    }
}
```

---

## 📊 ANALİTİKLER & İZLEME (Opsiyonel)

### Firebase Analytics Integration
```swift
// Track key events
Analytics.logEvent("expense_created", parameters: [
    "amount": expense.amount,
    "category": expense.category.rawValue,
    "group_id": expense.groupId.uuidString
])

Analytics.logEvent("group_created", parameters: [
    "member_count": memberCount
])

Analytics.logEvent("settlement_completed", parameters: [
    "amount": settlement.amount
])

// Track screen views
Analytics.logEvent(AnalyticsEventScreenView, parameters: [
    AnalyticsParameterScreenName: "HomeView",
    AnalyticsParameterScreenClass: "HomeView"
])
```

### Crashlytics Integration
```swift
import FirebaseCrashlytics

// Log custom errors
Crashlytics.crashlytics().log("Expense creation failed")
Crashlytics.crashlytics().setCustomValue(expense.amount, forKey: "expense_amount")
Crashlytics.crashlytics().record(error: error)
```

---

## 🧪 TEST SENARYOLARI

### Unit Tests Checklist
- [ ] User authentication (login, signup, logout)
- [ ] Expense creation with different split types
- [ ] Balance calculation accuracy
- [ ] Settlement algorithm correctness
- [ ] Currency conversion
- [ ] Date formatting
- [ ] Input validation

### UI Tests Checklist
- [ ] Login flow
- [ ] Create group flow
- [ ] Add expense flow
- [ ] Scan receipt flow
- [ ] Navigation between screens
- [ ] Dark/Light mode switching
- [ ] Pull-to-refresh functionality

### Integration Tests
- [ ] Supabase CRUD operations
- [ ] Real-time data sync
- [ ] Image upload/download
- [ ] Push notifications
- [ ] In-app purchase flow

---

## 🚀 DEPLOYMENT CHECKLIST

### Pre-Launch
- [ ] All features tested and working
- [ ] No critical bugs
- [ ] Performance optimized
- [ ] Accessibility verified
- [ ] Privacy policy created
- [ ] Terms of service created
- [ ] App Store Connect account ready
- [ ] Apple Developer Program membership active

### App Store Connect Setup
- [ ] Create app record
- [ ] Upload app icon
- [ ] Add screenshots (required sizes):
  - 6.7" (iPhone 15 Pro Max): 1290 x 2796
  - 6.5" (iPhone 14 Plus): 1284 x 2778
  - 5.5" (iPhone 8 Plus): 1242 x 2208
- [ ] Write app description (max 4000 chars)
- [ ] Add keywords (max 100 chars)
- [ ] Set pricing & availability
- [ ] Add age rating
- [ ] Submit for review

### Post-Launch
- [ ] Monitor crash reports
- [ ] Track user feedback
- [ ] Plan updates and new features
- [ ] Marketing and promotion
- [ ] Community engagement

---

## 💡 ÖNERİLEN GELİŞTİRMELER (Gelecek Versiyonlar)

### Version 1.1
- [ ] Widgets (iOS 17+)
- [ ] Live Activities (ongoing expenses)
- [ ] Siri Shortcuts
- [ ] Apple Watch app

### Version 1.2
- [ ] Group chat feature
- [ ] Expense comments/notes
- [ ] Expense attachments (multiple photos)
- [ ] Split by percentage custom UI

### Version 1.3
- [ ] Bank account integration (Plaid/TrueLayer)
- [ ] Automatic expense categorization (ML)
- [ ] Receipt OCR improvements
- [ ] Multi-language support

### Version 2.0
- [ ] macOS app
- [ ] iPad optimization
- [ ] Advanced budgeting tools
- [ ] Financial insights & tips
- [ ] Gamification (achievements, badges)

---

## 🎓 KODLAYICI İÇİN İPUÇLARI

### SwiftUI Best Practices
```swift
// ✅ DOĞRU: Computed properties for derived data
var totalAmount: Double {
    expenses.reduce(0) { $0 + $1.amount }
}

// ❌ YANLIŞ: @State for derived data
@State private var totalAmount: Double = 0

// ✅ DOĞRU: ViewModels için @StateObject (owner)
@StateObject private var viewModel = ExpenseViewModel()

// ✅ DOĞRU: Passed ViewModels için @ObservedObject
@ObservedObject var viewModel: ExpenseViewModel

// ✅ DOĞRU: Extract complex views
var headerSection: some View {
    VStack { ... }
}

// ✅ DOĞRU: PreferenceKey for complex layouts
struct HeightPreferenceKey: PreferenceKey { ... }
```

### Async/Await Patterns
```swift
// ✅ DOĞRU: Structured concurrency
func loadData() async {
    async let groups = fetchGroups()
    async let expenses = fetchExpenses()
    
    let (loadedGroups, loadedExpenses) = await (groups, expenses)
    self.groups = loadedGroups
    self.expenses = loadedExpenses
}

// ✅ DOĞRU: Error handling
func createExpense() async {
    do {
        let expense = try await service.createExpense(...)
        self.expenses.append(expense)
    } catch {
        self.errorMessage = error.localizedDescription
    }
}

// ✅ DOĞRU: MainActor için proper usage
@MainActor
class ViewModel: ObservableObject {
    @Published var data: [Item] = []
    
    func loadData() async {
        // UI updates are safe here
        let items = await fetchItems()
        self.data = items // No need for DispatchQueue.main
    }
}
```

### Performance Tips
```swift
// ✅ DOĞRU: Lazy loading
LazyVStack {
    ForEach(items) { item in
        ItemView(item: item)
    }
}

// ✅ DOĞRU: Equatable for complex models
struct Expense: Equatable {
    static func == (lhs: Expense, rhs: Expense) -> Bool {
        lhs.id == rhs.id
    }
}

// ✅ DOĞRU: Task cancellation
.task {
    await loadData()
}
.onDisappear {
    // Task is automatically cancelled
}

// ✅ DOĞRU: Memoization
@State private var cachedImage: UIImage?

var processedImage: UIImage? {
    if let cached = cachedImage {
        return cached
    }
    let processed = heavyImageProcessing()
    cachedImage = processed
    return processed
}
```

---

## 📚 YARDIMCI KAYNAKLAR

### Official Documentation
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui/)
- [Supabase Swift SDK](https://github.com/supabase/supabase-swift)
- [StoreKit 2 Guide](https://developer.apple.com/storekit/)
- [Vision Framework](https://developer.apple.com/documentation/vision)

### Tutorials & Examples
- [Hacking with Swift - SwiftUI](https://www.hackingwithswift.com/quick-start/swiftui)
- [SwiftUI Lab](https://swiftui-lab.com/)
- [Supabase Auth Tutorial](https://supabase.com/docs/guides/auth)

### Design Resources
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [SF Symbols App](https://developer.apple.com/sf-symbols/)
- [iOS Design Resources](https://developer.apple.com/design/resources/)

---

## ❓ SORU & CEVAP

**S: OCR için hangi dili desteklemeliyim?**
**C:** Vision framework otomatik dil algılama yapar. Türkçe, İngilizce ve çoğu Avrupa dili desteklenir.

**S: Offline mode nasıl implement edilir?**
**C:** Local CoreData cache + sync on connection restore. Supabase Realtime ile conflict resolution.

**S: Fatura fotoğraflarını nasıl sıkıştırmalıyım?**
**C:** Upload öncesi JPG compression (0.7 quality) ve max 1024px width resize.

**S: Push notification için backend gerekli mi?**
**C:** Supabase Edge Functions veya Cloud Functions kullanarak backend-less notification gönderilebilir.

**S: Grup boyutu limiti olmalı mı?**
**C:** Free: 10 kişi/grup, Premium: 50 kişi/grup önerilir.

---

## 🎉 SONUÇ

Bu README.md dosyası, **BillSplitr** uygulamasını baştan sona geliştirmek için gereken tüm bilgileri içermektedir. Kodlayıcı yapay zeka, bu dokümandaki:

1. ✅ Teknik mimariyi
2. ✅ Veritabanı şemasını
3. ✅ UI/UX tasarım ilkelerini
4. ✅ Adım adım geliştirme planını
5. ✅ Kod örneklerini
6. ✅ Best practice'leri

takip ederek, modern, güvenli, performanslı ve kullanıcı dostu bir mobil uygulama geliştirebilir.

### Başarı Kriterleri
- ✅ 2025 tasarım trendlerine uygun, minimal ve şık UI
- ✅ Dark/Light mode tam desteği
- ✅ Akıcı animasyonlar ve etkileşimler
- ✅ Supabase ile güvenli backend entegrasyonu
- ✅ OCR ile fatura tarama
- ✅ Akıllı borç hesaplama algoritması
- ✅ Premium features ve monetization
- ✅ App Store'a yayına hazır kalite

**Geliştirme süresinde bol şans! 🚀**