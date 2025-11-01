### ✅ PHASE 6: TEST SENARYOLARI - 2-3 saat

#### 6.1. Unit Tests

**TALIMÂT:**
```
Test dosyaları oluştur: BillSplitrTests/

1. WalletTests.swift
   - testWalletCreation: Yeni kullanıcı oluşturulduğunda wallet otomatik oluşuyor mu?
   - testAddBalance: Bakiye ekleme doğru çalışıyor mu?
   - testInsufficientBalance: Yetersiz bakiye kontrolü çalışıyor mu?
   - testBalanceDeduction: Bakiye düşme işlemi doğru mu?
   - testNegativeBalance: Negatif bakiyeye izin vermiyor mu?

2. GroupShareTests.swift
   - testEqualSplit: Eşit bölme doğru hesaplanıyor mu?
     * 100 TL / 3 kişi = 33.33, 33.33, 33.34
   - testCustomSplit: Özel tutarlar toplamı doğru mu?
   - testLeaderNotPaying: Lider payını ödemiyor mu (otomatik 'paid')?
   - testPaymentFlow: Ödeme akışı bakiyeleri doğru güncelliyor mu?
   - testAllSharesPaid: Tüm paylar ödenince expense 'closed' oluyor mu?

3. TransactionTests.swift
   - testTransactionCreation: Transaction doğru oluşuyor mu?
   - testRollback: Hata durumunda rollback çalışıyor mu?
   - testConcurrentPayments: Aynı anda iki ödeme yapılırsa?

4. QRPaymentTests.swift
   - testQRGeneration: QR kod benzersiz oluşuyor mu?
   - testQRExpiration: Süresi dolan QR kod reddediliyor mu?
   - testQRSingleUse: Aynı QR iki kez kullanılamıyor mu?

ÖRNEK TEST:
```swift
func testEqualSplit() {
    let total: Decimal = 100.00
    let memberCount = 3
    
    let shares = calculateEqualSplit(total: total, memberCount: memberCount)
    
    XCTAssertEqual(shares[0], 33.33)
    XCTAssertEqual(shares[1], 33.33)
    XCTAssertEqual(shares[2], 33.34)
    XCTAssertEqual(shares.reduce(0, +), total) // Toplam kontrolü
}

func testPaymentFlow() async throws {
    // Setup
    let expense = createTestExpense(amount: 120, memberCount: 4)
    let share = createTestShare(expenseId: expense.id, amount: 30)
    
    // Execute
    let result = try await pay_group_share(
        shareId: share.id,
        paymentMethod: "wallet_balance"
    )
    
    // Assert
    XCTAssertTrue(result.success)
    XCTAssertEqual(result.new_balance, initialBalance - 30)
    
    // Verify leader balance increased
    let leaderWallet = try await fetchWallet(userId: expense.leaderId)
    XCTAssertEqual(leaderWallet.balance, initialLeaderBalance + 30)
}
```

---

#### 6.2. UI Tests

**TALIMÂT:**
```
Test dosyaları: BillSplitrUITests/

1. WalletUITests.swift
   Test: Bakiye ekleme akışı
   - Cüzdan sayfasını aç
   - "Bakiye Ekle" butonuna tap
   - 100 TL gir
   - Kartı seç
   - Onayla
   - Success animation göründü mü?
   - Bakiye güncellendi mi?

2. QRPaymentUITests.swift
   Test: QR ödeme akışı
   - ÖDE tab'ına tap
   - "QR Kod ile Öde" kartına tap
   - Demo QR göster (mock)
   - Tarama simülasyonu
   - Ödeme onayı
   - Success mesajı
   - Makbuz gösterimi

3. GroupExpenseUITests.swift
   Test: Grup harcaması oluşturma
   - "Grup Harcaması" kartına tap
   - Grup seç
   - Tutar gir (100 TL)
   - Açıklama: "Test Harcama"
   - 3 üye seç
   - "Eşit Böl"
   - Onaylama (33.33 x 3 = 100)
   - Oluştur
   - Success gösterildi mi?
   - Bildirimler gitti mi?

4. PayShareUITests.swift
   Test: Pay ödeme
   - Bekleyen ödemeler listesinde ilk pay
   - "Öde" butonuna tap
   - Ödeme yöntemi seç
   - Onayla
   - Success animation
   - Bakiye güncellemesi

ÖRNEK UI TEST:
```swift
func testAddMoneyFlow() throws {
    let app = XCUIApplication()
    app.launch()
    
    // Navigate to wallet
    app.tabBars.buttons["Cüzdan"].tap()
    
    // Tap add money
    app.buttons["Bakiye Ekle"].tap()
    
    // Enter amount
    let amountField = app.textFields["Amount"]
    amountField.tap()
    amountField.typeText("100")
    
    // Select card
    app.buttons["Default Card"].tap()
    
    // Confirm
    app.buttons["Bakiye Ekle"].tap()
    
    // Wait for success
    let successAlert = app.staticTexts["Ödeme Başarılı!"]
    XCTAssertTrue(successAlert.waitForExistence(timeout: 5))
    
    // Verify balance updated
    let balanceText = app.staticTexts.matching(identifier: "balance").firstMatch
    XCTAssertTrue(balanceText.label.contains("100"))
}
```

---

#### 6.3. Integration Tests (Supabase)

**TALIMÂT:**
```
Test ortamı: Test Supabase project kullan

1. DatabaseIntegrationTests.swift
   - testUserWalletCreation: User insert → Wallet otomatik oluşuyor mu?
   - testGroupShareCreation: Expense insert → Shares otomatik oluşuyor mu?
   - testTransactionRollback: Hata durumunda tüm işlemler geri alınıyor mu?
   - testRLSPolicies: Kullanıcı sadece kendi verilerini görebiliyor mu?

2. NotificationIntegrationTests.swift
   - testShareCreatedNotification: Share oluşunca bildirim gidiyor mu?
   - testPaymentNotification: Ödeme yapılınca lider bildirimi alıyor mu?
   - testBatchNotifications: Toplu bildirimler doğru gidiyor mu?

3. RealtimeIntegrationTests.swift
   - testRealtimeSubscription: Realtime güncellemeler çalışıyor mu?
   - testActivityFeed: Yeni activity anında görünüyor mu?

ÖRNEK INTEGRATION TEST:
```swift
func testUserWalletCreation() async throws {
    // Create user
    let user = try await supabase.auth.signUp(
        email: "test@example.com",
        password: "testpass123"
    )
    
    // Check wallet auto-created
    let wallet = try await supabase
        .from("wallets")
        .select()
        .eq("user_id", user.user.id)
        .single()
        .execute()
    
    XCTAssertNotNil(wallet)
    XCTAssertEqual(wallet.balance, 0.00)
    XCTAssertEqual(wallet.currency, "TRY")
}
```

---

#### 6.4. Edge Case Tests

**TALIMÂT:**
```
Özel durumlar ve sınır testleri:

1. Concurrent Payment Test:
   Senaryo: İki kullanıcı aynı anda aynı share'i ödemeye çalışıyor
   Beklenen: İlk tamamlanan kazanır, diğeri "Already paid" hatası

2. Insufficient Balance Test:
   Senaryo: Kullanıcının 50 TL bakiyesi var, 100 TL ödemeye çalışıyor
   Beklenen: "Yetersiz bakiye" hatası, bakiye değişmedi

3. Expired QR Test:
   Senaryo: 15 dakika önce oluşturulan QR kod taranıyor
   Beklenen: "QR kod süresi doldu" hatası

4. Deleted User Test:
   Senaryo: Grup harcaması var, bir üye hesabını sildi
   Beklenen: Silinen kullanıcının payları "cancelled" olsun

5. Rounding Error Test:
   Senaryo: 100 TL 3 kişiye bölünüyor
   Beklenen: 33.33 + 33.33 + 33.34 = 100.00 (tam)

6. Network Failure Test:
   Senaryo: Ödeme sırasında internet bağlantısı kesildi
   Beklenen: Transaction rollback, retry seçeneği

7. Zero Balance Test:
   Senaryo: Bakiye tam 0, harcama yapılmaya çalışılıyor
   Beklenen: "Bakiye yetersiz" uyarısı

8. Duplicate Transaction Test:
   Senaryo: Aynı transaction ID ile iki kez işlem
   Beklenen: İkincisi reddedilir

ÖRNEK EDGE CASE TEST:
```swift
func testConcurrentPayment() async throws {
    let shareId = createTestShare()
    
    // Two users try to pay simultaneously
    async let payment1 = pay_group_share(shareId: shareId, userId: user1Id)
    async let payment2 = pay_group_share(shareId: shareId, userId: user2Id)
    
    let results = try await [payment1, payment2]
    
    // Only one should succeed
    let successCount = results.filter { $0.success }.count
    XCTAssertEqual(successCount, 1)
    
    // Other should fail with "already paid"
    let failedResult = results.first { !$0.success }
    XCTAssertTrue(failedResult?.message.contains("already paid") ?? false)
}
```

---

### ✅ PHASE 7: GÜVENLİK VE OPTİMİZASYON - 2-3 saat

#### 7.1. Güvenlik Önlemleri

**TALIMÂT:**
```
1. KART BİLGİLERİ GÜVENLİĞİ:
   ⚠️ DEMO UYGULAMASI İÇİN ÖZEL KURALLARI:
   
   - Gerçek kart numarasını ASLA kaydetme
   - Sadece masked numara kaydet (son 4 hane)
   - CVV'yi hiçbir zaman DB'ye yazma
   - Demo kartlar için belirli pattern kullan
   
   Validation:
   ```swift
   func isValidDemoCard(number: String) -> Bool {
       let demoCards = [
           "4242424242424242", // Visa
           "5555555555554444", // Mastercard
           "378282246310005"   // Amex
       ]
       return demoCards.contains(number)
   }
   
   func maskCardNumber(_ number: String) -> String {
       let last4 = String(number.suffix(4))
       return "**** **** **** \(last4)"
   }
   ```

2. BAKİYE İŞLEMLERİ GÜVENLİĞİ:
   - Tüm bakiye işlemleri DB transaction içinde
   - Rollback mekanizması
   - Double spending prevention
   - Negative balance check (constraint)
   
   SQL:
   ```sql
   BEGIN;
       -- Bakiye kontrolü
       SELECT balance FROM wallets WHERE id = wallet_id FOR UPDATE;
       
       -- Yetersizse ROLLBACK
       IF balance < amount THEN
           ROLLBACK;
           RAISE EXCEPTION 'Insufficient balance';
       END IF;
       
       -- İşlemi yap
       UPDATE wallets SET balance = balance - amount WHERE id = wallet_id;
       INSERT INTO transactions (...);
   COMMIT;
   ```

3. RLS (ROW LEVEL SECURITY) KONTROL:
   - Her tablo için RLS aktif mi kontrol et
   - Kullanıcı sadece kendi verilerini görebiliyor mu?
   - Test senaryoları:
     * User A, User B'nin wallet'ını görebiliyor mu? → HAYIR
     * User A, dahil olmadığı grubun harcamalarını görebiliyor mu? → HAYIR

4. SQL INJECTION PREVENTİON:
   - Parameterized queries kullan
   - User input validation
   - Supabase client otomatik handle eder

5. RATE LIMITING:
   - Ödeme işlemleri: Max 5/dakika per user
   - QR tarama: Max 10/dakika per user
   - API calls: Max 100/dakika per user

6. AUTHENTICATION TOKEN:
   - JWT token expiration: 1 saat
   - Refresh token: 7 gün
   - Auto logout on token expire
```

---

#### 7.2. Performance Optimizasyonları

**TALIMÂT:**
```
1. DATABASE QUERY OPTİMİZASYONU:
   
   - Indexes kontrol et (halihazırda schema'da var):
     ✓ wallets(user_id)
     ✓ transactions(wallet_id)
     ✓ group_expense_shares(expense_id, user_id)
   
   - Query optimization:
     ```sql
     -- ÖNCE (yavaş):
     SELECT * FROM transactions 
     WHERE wallet_id = 'xxx' 
     ORDER BY created_at DESC
     
     -- SONRA (hızlı):
     SELECT id, amount, description, created_at, transaction_type
     FROM transactions 
     WHERE wallet_id = 'xxx' 
     ORDER BY created_at DESC 
     LIMIT 20
     ```
   
   - Use EXPLAIN ANALYZE:
     ```sql
     EXPLAIN ANALYZE
     SELECT * FROM calculate_group_balances('group-id');
     ```

2. IMAGE CACHING:
   
   - NSCache kullan (receipt images, avatars)
   - Thumbnail generation (receipt preview)
   - Lazy loading
   
   ```swift
   class ImageCache {
       static let shared = ImageCache()
       private let cache = NSCache<NSString, UIImage>()
       
       func get(key: String) -> UIImage? {
           cache.object(forKey: key as NSString)
       }
       
       func set(image: UIImage, key: String) {
           cache.setObject(image, forKey: key as NSString)
       }
   }
   ```

3. LAZY LOADING & PAGINATION:
   
   - Transaction list: 20 item per page
   - Activity feed: 20 item per page
   - Infinite scroll implementation
   
   ```swift
   func loadMore() async {
       guard !isLoading && hasMore else { return }
       
       isLoading = true
       let newItems = try await fetchTransactions(
           offset: items.count,
           limit: 20
       )
       
       items.append(contentsOf: newItems)
       hasMore = newItems.count == 20
       isLoading = false
   }
   ```

4. REALTIME SUBSCRIPTION OPTİMİZASYONU:
   
   - Sadece gerekli tablolara subscribe
   - Unsubscribe on view dismiss
   - Debounce rapid updates
   
   ```swift
   let channel = supabase.channel("activities")
   
   channel.on(.insert, schema: "public", table: "activities") { payload in
       // Debounce: 500ms içinde birden fazla gelirse son birini al
       debouncer.debounce {
           handleNewActivity(payload)
       }
   }
   
   onDisappear {
       channel.unsubscribe()
   }
   ```

5. MEMORY MANAGEMENT:
   
   - Weak references for delegates
   - @StateObject vs @ObservedObject kullanımına dikkat
   - Large image'ler için autoreleasepool
   
   ```swift
   func processReceipts(_ receipts: [Receipt]) {
       for receipt in receipts {
           autoreleasepool {
               let image = loadImage(receipt.url)
               let thumbnail = generateThumbnail(image)
               cache.set(thumbnail, key: receipt.id)
           }
       }
   }
   ```

6. NETWORK OPTİMİZASYONU:
   
   - Batch requests (grup işlemlerinde)
   - Compression (image upload)
   - Retry mechanism with exponential backoff
   
   ```swift
   func uploadWithRetry(image: UIImage, maxAttempts: Int = 3) async throws -> String {
       var attempt = 0
       
       while attempt < maxAttempts {
           do {
               return try await upload(image)
           } catch {
               attempt += 1
               if attempt == maxAttempts { throw error }
               
               // Exponential backoff: 1s, 2s, 4s
               try await Task.sleep(nanoseconds: UInt64(pow(2.0, Double(attempt)) * 1_000_000_000))
           }
       }
       
       throw UploadError.maxAttemptsReached
   }
   ```
```

---

### ✅ PHASE 8: EXTRA FEATURES (Opsiyonel Premium) - 3-4 saat

#### 8.1. Banka Kartı Entegrasyonu (Gerçek Demo)

**TALIMÂT:**
```
⚠️ Bu kısım sadece demo amaçlıdır. Production'da Stripe/PayPal gibi PCI-compliant gateway kullanın.

1. DEMO CARD VALIDATION:
   - Luhn algoritması ile kart numarası kontrolü
   - Card type detection (Visa/Mastercard/Amex)
   - Expiry date validation
   
   ```swift
   func validateCardNumber(_ number: String) -> Bool {
       // Luhn algorithm
       let digits = number.compactMap { Int(String($0)) }
       let sum = digits.reversed().enumerated().reduce(0) { sum, pair in
           let (index, digit) = pair
           let doubled = index % 2 == 1 ? digit * 2 : digit
           return sum + (doubled > 9 ? doubled - 9 : doubled)
       }
       return sum % 10 == 0
   }
   
   func detectCardType(_ number: String) -> CardType {
       let prefix = String(number.prefix(2))
       
       switch prefix {
       case "34", "37": return .amex
       case "51"..."55": return .mastercard
       case "40"..."49": return .visa
       default: return .unknown
       }
   }
   ```

2. 3D SECURE SİMÜLASYONU:
   - OTP ekranı (demo 6 haneli kod: 123456)
   - 30 saniye countdown timer
   - Başarılı/başarısız animasyonları

3. APPLE PAY ENTEGRASYONU (İlerisi için):
   - PassKit framework kullanımı hazırlığı
   - PKPaymentAuthorizationViewController
```

---

#### 8.2. Fatura Ödeme Sistemi

**TALIMÂT:**
```
Premium özellik

1. BillPaymentSheet:
   - Fatura kategorisi seçimi:
     * Elektrik
     * Su
     * Doğalgaz
     * İnternet
     * Telefon
     * Diğer
   
   - Abone numarası input
   - Tutar input
   - Son ödeme tarihi
   - Recurring toggle (otomatik ödeme)

2. SQL TABLE:
   ```sql
   CREATE TABLE IF NOT EXISTS bill_payments (
       id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
       user_id UUID REFERENCES users(id) ON DELETE CASCADE,
       category TEXT NOT NULL,
       subscriber_number TEXT NOT NULL,
       amount NUMERIC(18,2) NOT NULL,
       due_date DATE,
       is_recurring BOOLEAN DEFAULT false,
       recurring_frequency TEXT, -- 'monthly', 'quarterly'
       next_payment_date DATE,
       status TEXT DEFAULT 'pending',
       transaction_id UUID REFERENCES transactions(id),
       created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
   );
   ```

3. RECURRING PAYMENT:
   - Background task (her gün kontrol)
   - Vade tarihi 3 gün önce bildirim
   - Otomatik ödeme (recurring ise)
   - Email confirmation
```

---

#### 8.3. Para Transferi (P2P)

**TALIMÂT:**
```
Kullanıcılar arası para gönderme

1. SendMoneySheet:
   - Alıcı seçimi:
     * Grup üyelerinden seç
     * Email ile ara
     * Telefon ile ara
   
   - Tutar input
   - Not input (opsiyonel)
   - "Gönder" butonu

2. SQL FUNCTION:
   ```sql
   CREATE OR REPLACE FUNCTION transfer_money(
       p_sender_id UUID,
       p_receiver_id UUID,
       p_amount NUMERIC(18,2),
       p_note TEXT DEFAULT NULL
   )
   RETURNS TABLE (
       success BOOLEAN,
       message TEXT,
       transaction_id UUID
   ) AS $
   DECLARE
       v_sender_wallet_id UUID;
       v_receiver_wallet_id UUID;
       v_sender_balance NUMERIC(18,2);
       v_transaction_id UUID;
   BEGIN
       -- Wallet'ları al
       SELECT id, balance INTO v_sender_wallet_id, v_sender_balance
       FROM wallets WHERE user_id = p_sender_id;
       
       SELECT id INTO v_receiver_wallet_id
       FROM wallets WHERE user_id = p_receiver_id;
       
       -- Bakiye kontrolü
       IF v_sender_balance < p_amount THEN
           RETURN QUERY SELECT false, 'Yetersiz bakiye', NULL::UUID;
           RETURN;
       END IF;
       
       BEGIN
           -- Gönderenin bakiyesinden düş
           UPDATE wallets SET balance = balance - p_amount WHERE id = v_sender_wallet_id;
           
           -- Gönderenin transaction
           INSERT INTO transactions (
               wallet_id, transaction_type, amount, description, status, completed_at
           ) VALUES (
               v_sender_wallet_id, 'transfer_sent', p_amount, 
               'Para gönderimi: ' || COALESCE(p_note, ''), 'completed', NOW()
           ) RETURNING id INTO v_transaction_id;
           
           -- Alıcının bakiyesine ekle
           UPDATE wallets SET balance = balance + p_amount WHERE id = v_receiver_wallet_id;
           
           -- Alıcının transaction
           INSERT INTO transactions (
               wallet_id, transaction_type, amount, description, status, completed_at
           ) VALUES (
               v_receiver_wallet_id, 'transfer_received', p_amount,
               'Para alındı: ' || COALESCE(p_note, ''), 'completed', NOW()
           );
           
           -- Bildirim
           INSERT INTO notifications (
               user_id, title, body, type, reference_id
           ) VALUES (
               p_receiver_id,
               'Para Aldınız',
               p_amount || ' TL alındı',
               'money_received',
               v_transaction_id
           );
           
           RETURN QUERY SELECT true, 'Transfer başarılı', v_transaction_id;
           
       EXCEPTION WHEN OTHERS THEN
           RETURN QUERY SELECT false, 'Transfer başarısız: ' || SQLERRM, NULL::UUID;
       END;
   END;
   $ LANGUAGE plpgsql;
   ```

3. UI FLOW:
   - Send money → Receiver select → Amount → Confirm
   - Success animation
   - Both users get notification
```

---

#### 8.4. Harcama Analizi ve İstatistikler

**TALIMÂT:**
```
Premium analytics dashboard

1. AnalyticsView:
   - Date range selector (bu ay, bu yıl, özel)
   - Total spending
   - Category breakdown (pie chart)
   - Monthly trend (line chart)
   - Top merchants
   - Average transaction
   - Busiest day/time

2. SQL QUERIES:
   ```sql
   -- Kategori bazlı harcama
   SELECT 
       category,
       SUM(amount) as total,
       COUNT(*) as count,
       AVG(amount) as average
   FROM expenses
   WHERE paid_by = userId
     AND expense_date >= start_date
     AND expense_date <= end_date
   GROUP BY category
   ORDER BY total DESC;
   
   -- Aylık trend
   SELECT 
       DATE_TRUNC('month', expense_date) as month,
       SUM(amount) as total
   FROM expenses
   WHERE paid_by = userId
   GROUP BY month
   ORDER BY month DESC
   LIMIT 12;
   
   -- En çok harcama yapılan gün
   SELECT 
       EXTRACT(DOW FROM expense_date) as day_of_week,
       COUNT(*) as count,
       SUM(amount) as total
   FROM expenses
   WHERE paid_by = userId
   GROUP BY day_of_week
   ORDER BY total DESC;
   ```

3. CHARTS:
   - SwiftUI Charts kullan
   - Interactive tooltips
   - Export to PDF
```

---

### ✅ PHASE 9: FİNAL TOUCHES & POLISH - 2-3 saat

#### 9.1. Onboarding Flow

**TALIMÂT:**
```
İlk açılışta gösterilecek

1. OnboardingView (3 sayfa):
   
   Sayfa 1:
   - Başlık: "Hoş Geldiniz!"
   - Açıklama: "BillSplitr ile grup harcamalarınızı kolayca yönetin"
   - İllüstrasyon: People sharing money
   - "İleri" butonu
   
   Sayfa 2:
   - Başlık: "QR ile Hızlı Ödeme"
   - Açıklama: "QR kod okutarak anında ödeme yapın"
   - İllüstrasyon: QR code scanning
   - "İleri" butonu
   
   Sayfa 3:
   - Başlık: "Otomatik Pay Hesaplama"
   - Açıklama: "Grup harcamalarında paylar otomatik hesaplanır"
   - İllüstrasyon: Calculator/Split
   - "Başlayalım" butonu

2. Permission Requests:
   - Camera permission (QR için)
   - Notification permission
   - Her birinin açıklaması

3. @AppStorage("hasSeenOnboarding") ile kontrol
```

---

#### 9.2. Empty States

**TALIMÂT:**
```
Tüm liste ekranları için empty state tasarla:

1. Wallet - Kart Yok:
   - İkon: creditcard.trianglebadge.exclamationmark
   - Başlık: "Henüz Kart Eklemediniz"
   - Açıklama: "Hızlı ödeme için kart ekleyin"
   - Aksiyon: "Kart Ekle" butonu

2. Transactions - İşlem Yok:
   - İkon: doc.text.magnifyingglass
   - Başlık: "Henüz İşlem Yapılmadı"
   - Açıklama: "İlk işleminizi yapın"

3. Pending Payments - Bekleyen Ödeme Yok:
   - İkon: checkmark.circle.fill (yeşil)
   - Başlık: "Harika! Tüm Ödemeler Tamam"
   - Açıklama: "Bekleyen ödemeniz bulunmuyor"

4. Notifications - Bildirim Yok:
   - İkon: bell.slash
   - Başlık: "Bildirim Yok"
   - Açıklama: "Yeni bildirimleriniz burada görünecek"
```

---

#### 9.3. Error Handling & Alerts

**TALIMÂT:**
```
Kullanıcı dostu hata mesajları:

1. Network Errors:
   - Başlık: "Bağlantı Hatası"
   - Mesaj: "İnternet bağlantınızı kontrol edin"
   - Aksiyon: "Tekrar Dene" butonu

2. Insufficient Balance:
   - Başlık: "Yetersiz Bakiye"
   - Mesaj: "Bakiyeniz bu işlem için yeterli değil"
   - Aksiyon: "Bakiye Ekle" butonu

3. Invalid QR:
   - Başlık: "Geçersiz QR Kod"
   - Mesaj: "Bu QR kod tanınmıyor"
   - Aksiyon: "Tekrar Tara" butonu

4. Payment Failed:
   - Başlık: "Ödeme Başarısız"
   - Mesaj: "İşlem sırasında bir hata oluştu"
   - Aksiyon: "Destek" ve "Tekrar Dene" butonları

Kod örneği:
```swift
enum AppError: LocalizedError {
    case networkError
    case insufficientBalance(current: Double, required: Double)
    case invalidQR
    case paymentFailed(reason: String)
    
    var errorDescription: String? {
        switch self {
        case .networkError:
            return "İnternet bağlantınızı kontrol edin"
        case .insufficientBalance(let current, let required):
            return "Bakiyeniz ₺\(current). İşlem için ₺\(required) gerekli."
        case .invalidQR:
            return "Bu QR kod tanınmıyor veya süresi dolmuş"
        case .paymentFailed(let reason):
            return "Ödeme başarısız: \(reason)"
        }
    }
}
```
```

---

#### 9.4. Loading States

**TALIMÂT:**
```
Tüm async işlemler için loading göster:

1.Tab Bar'ı 5 tab'e çıkar:
1. Ana Sayfa (house.fill)
2. Gruplar (person.2.fill)
3. ÖDE (qrcode.viewfinder) - MERKEZ, BÜYÜK, ÖZEL TASARIM
4. Aktivite (clock.fill)
5. Profil (person.circle.fill)

ÖDE TAB ÖZELLİKLERİ:
- Diğer tablardan 1.5x büyük
- Yuvarlak background (gradient: primary → secondary)
- Floating effect (shadow + elevation)
- Tap animation (scale + haptic feedback)
- Badge: Bekleyen grup payları sayısı
```

**CUSTOM TAB BAR IMPLEMENTASYONU:**
```swift
// CustomTabBarItem for ÖDE button
struct PaymentTabButton: View {
    @Binding var selectedTab: Int
    let pendingPaymentsCount: Int
    
    var body: some View {
        Button {
            selectedTab = 2
            HapticManager.impact(style: .medium)
        } label: {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color("Primary"), Color("Secondary")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 70, height: 70)
                    .shadow(color: Color("Primary").opacity(0.4), radius: 12, x: 0, y: 6)
                
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)
                
                if pendingPaymentsCount > 0 {
                    Text("\(pendingPaymentsCount)")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                        .padding(4)
                        .background(Color.red)
                        .clipShape(Circle())
                        .offset(x: 22, y: -22)
                }
            }
        }
        .offset(y: -15)
    }
}
```

---

#### 2.2. PaymentHomeView (ÖDE Ana Sayfası)

**TALIMÂT:**
```
ÖDE tab'ına tıklandığında açılacak sayfa

1. HEADER SECTION:
   - "Ödeme Yap" başlığı
   - Cüzdan bakiyesi (büyük, glassmorphism card)
   - SQL: SELECT balance, currency FROM wallets WHERE user_id = currentUserId

2. QUICK PAYMENT OPTIONS (Grid 2x2):
   Kart 1: QR Kod ile Öde
   - Ikon: qrcode.viewfinder (büyük)
   - Açıklama: "Kare kod okutarak öde"
   - Tap → QRScannerView

   Kart 2: Grup Harcaması
   - Ikon: person.2.square.stack.fill
   - Açıklama: "Yeni grup harcaması ekle"
   - Tap → CreateGroupExpenseSheet

   Kart 3: Kişiye Öde
   - Ikon: person.crop.circle.badge.plus
   - Açıklama: "Başka kullanıcıya gönder"
   - Tap → SendMoneySheet

   Kart 4: Fatura Öde
   - Ikon: doc.text.fill
   - Açıklama: "Elektrik, su, internet..."
   - Tap → BillPaymentSheet (Premium feature)

3. PENDING PAYMENTS SECTION:
   - SQL: SELECT ges.*, e.description, e.amount, e.currency, g.name as group_name, u.full_name as leader_name FROM group_expense_shares ges JOIN expenses e ON ges.expense_id = e.id JOIN groups g ON e.group_id = g.id JOIN users u ON e.leader_id = u.id WHERE ges.user_id = currentUserId AND ges.payment_status = 'pending' ORDER BY e.expense_date DESC
   
   - "Bekleyen Ödemeler" başlığı + Count badge
   - Liste (max 5 göster)
   - Her pending payment row:
     * Grup ikonu
     * Harcama açıklaması
     * Lider ismi
     * Payın miktarı (kırmızı, bold)
     * "Öde" butonu (primary, compact)
   - Tap → PayGroupShareSheet(shareId)
   - "Tümünü Gör" butonu

4. RECENT PAYMENTS (Son 5 Ödeme):
   - SQL: SELECT t.* FROM transactions t WHERE t.wallet_id = (SELECT id FROM wallets WHERE user_id = currentUserId) AND t.transaction_type IN ('payment', 'group_share_paid') ORDER BY t.created_at DESC LIMIT 5
   - Compact list
   - Her row:
     * Ikon + Description
     * Tutar
     * Zaman damgası
   - "Tümünü Gör" → TransactionHistoryView

5. DEMO QR GENERATOR (Debug için):
   - "Demo QR Oluştur" butonu (sadece dev mode)
   - Sheet açılsın:
     * Merchant name input
     * Amount input
     * "Oluştur" butonu
     * SQL: SELECT generate_demo_qr_payment('Starbucks', 45.50, 'TRY')
     * QR kod göster (QRCodeImage)
```

---

#### 2.3. QRScannerView (QR Tarama Ekranı)

**TALIMÂT:**
```
Full screen camera view

1. CAMERA PREVIEW:
   - AVCaptureSession kullan
   - Real-time QR detection (AVMetadataObjectTypeQRCodeObject)
   - Overlay frame (1:1 aspect ratio, merkez)
   - Animasyonlu tarama çizgisi (yukarı-aşağı sweep)
   - Başarılı tarama: Yeşil checkmark animasyonu + haptic

2. UI ELEMENTS:
   - Top bar:
     * Close button (sol üst)
     * Başlık: "QR Kodu Tara"
     * Torch button (sağ üst)
   
   - Bottom section (glassmorphism):
     * "QR kodu çerçeve içine getirin" talimatı
     * Bakiye gösterimi
     * "Galeri" butonu (QR fotoğrafından okuma)

3. QR TARAMA SONRASI:
   - QR code decode edildiğinde:
     * SQL: SELECT * FROM qr_payments WHERE qr_code = scannedCode
     * Merchant name, amount, description çek
   
   - PaymentConfirmationSheet açılsın:
     * Merchant logosu (placeholder)
     * Merchant name (büyük)
     * Amount (çok büyük, bold)
     * Currency
     * Description
     * Payment method selector (kart listesi)
     * "Grup harcaması olarak kaydet" toggle
       - Açıksa: Grup seçici göster
     * "Onayla ve Öde" butonu

4. ÖDEME İŞLEMİ:
   SQL: SELECT * FROM process_qr_payment(
       scannedCode, 
       currentUserId, 
       createGroupExpense, 
       selectedGroupId
   )

   Success:
   - Loading animation (2 sn)
   - Success animation (checkmark + confetti)
   - Makbuz gösterimi
   - "Paylaş" ve "Kapat" butonları

   Eğer grup harcaması oluşturulduysa:
   - "Paylar hesaplandı" mesajı
   - Grup üye listesi (kimler ödeyecek)
   - "Grup Detayına Git" butonu

5. ERROR HANDLING:
   - Geçersiz QR: "Bu QR kod tanınmıyor"
   - Süresi dolmuş: "QR kod süresi doldu"
   - Yetersiz bakiye: "Bakiye yetersiz. Bakiye ekle?" + Action button
   - Network error: "Bağlantı hatası. Tekrar dene"
```

**CAMERA PERMISSION:**
```swift
// Request camera permission
func requestCameraPermission() async -> Bool {
    await AVCaptureDevice.requestAccess(for: .video)
}

// Check permission status
switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized: // Start camera
    case .notDetermined: // Request
    case .denied, .restricted: // Show settings alert
}
```

---

#### 2.4. PayGroupShareSheet (Grup Payı Ödeme)

**TALIMÂT:**
```
Sheet Modal (Medium detent)

İçerik:
1. EXPENSE DETAILS CARD:
   - SQL: SELECT ges.*, e.*, g.name as group_name, g.icon, u.full_name as leader_name, u.avatar_url FROM group_expense_shares ges JOIN expenses e ON ges.expense_id = e.id JOIN groups g ON e.group_id = g.id JOIN users u ON e.leader_id = u.id WHERE ges.id = shareId
   
   - Grup ikonu + ismi
   - Harcama açıklaması
   - Toplam tutar
   - Lider ismi ve avatarı
   - Tarih
   - Kategori

2. YOUR SHARE SECTION:
   - "Senin Payın" başlığı
   - Tutar (büyük, kırmızı, bold)
   - Split detayları (kaç kişiye bölündü)
   - Diğer üyelerin durumu:
     * Ödeyenler (yeşil checkmark)
     * Ödemeyenler (kırmızı pending)

3. PAYMENT METHOD SELECTION:
   - "Ödeme Yöntemi" başlığı
   - Cüzdan bakiyesi (default)
     * Bakiye gösterimi
     * Yetersizse uyarı + "Bakiye Ekle" butonu
   - Kayıtlı kartlar (radio buttons)

4. CONFIRM BUTTON:
   - "Payımı Öde" butonu (primary, büyük)
   - Disabled durumları:
     * Yetersiz bakiye
     * Ödeme yöntemi seçilmemiş
   
   - Tap edilince:
     1. Confirmation alert: "₺X tutarında ödeme yapılacak. Onaylıyor musunuz?"
     2. Loading animation
     3. SQL: SELECT * FROM pay_group_share(shareId, paymentMethod, cardId)
     4. Success animation
     5. Toast: "Ödeme başarılı! Lidere bildirim gönderildi"
     6. Sheet dismiss
     7. Notifications trigger

5. ADDITIONAL INFO:
   - "Bu ödeme sonrası bakiyeniz: ₺X olacak"
   - "Ödeme liderin cüzdanına eklenecek"
```

---

### ✅ PHASE 3: GRUP HARCAMASI OLUŞTURMA - 4-5 saat

#### 3.1. CreateGroupExpenseSheet (Grup Harcaması Ekleme)

**TALIMÂT:**
```
Sheet Modal (Full screen)

Multi-step form (4 adım):

STEP 1: Grup ve Temel Bilgiler
- Grup seçici:
  * SQL: SELECT g.*, COUNT(gm.user_id) as member_count FROM groups g JOIN group_members gm ON g.id = gm.group_id WHERE gm.user_id = currentUserId GROUP BY g.id
  * Grid layout (2 columns)
  * Her grup kartı: İkon, isim, üye sayısı
  * Seçili olan: Border highlight
  
- Amount TextField (büyük, merkez)
- Currency selector
- Description TextField
- Category picker (horizontal scroll)
- Date picker (default: bugün)

STEP 2: Pay Dağılımı
- "Ben ödedim, paylaşalım" başlığı
- Split type selector:
  * Eşit (default)
  * Özel tutarlar
  * Yüzde bazlı
  * Tam tutar (sadece ben)

- Grup üyeleri listesi:
  * SQL: SELECT u.* FROM users u JOIN group_members gm ON u.id = gm.user_id WHERE gm.group_id = selectedGroupId
  * Her üye row:
    - Avatar
    - İsim
    - Checkbox (seçili mi?)
    - Pay tutarı (editable veya auto-calculated)
  
- Pay özeti (alt):
  * Toplam: ₺X
  * Kalan: ₺Y (0 olmalı)
  * Seçili üye sayısı
  * Kişi başı: ₺Z

- Validation:
  * Eşit bölmede: Auto calculate
  * Özel tutarlarda: Sum == total check
  * En az 2 kişi seçili olmalı (sen dahil)

STEP 3: Ek Detaylar (Opsiyonel)
- Receipt photo:
  * Camera button
  * Gallery button
  * Preview
  * Crop/rotate options

- Notes TextEditor
- Location (optional)
  * "Mevcut konumu kullan" butonu
  * Manual input

- Tags (optional)
  * Chip input
  * Önerilen taglar: #tatil #market #restoran

- Tekrarlayan harcama toggle:
  * Frequency picker (günlük/haftalık/aylık)
  * End date picker

STEP 4: Önizleme ve Onay
- Tüm bilgileri özet card'da göster
- Pay dağılımı detayı
- "Harcama oluştur ve bildir" butonu

SQL İŞLEMLER:
1. Receipt varsa upload:
   - Supabase Storage'a yükle
   - URL al

2. Expense insert:
   INSERT INTO expenses (
       group_id,
       paid_by,
       leader_id,
       amount,
       currency,
       description,
       category,
       expense_date,
       receipt_url,
       notes,
       location,
       tags,
       is_group_expense,
       split_type,
       auto_calculate_shares
   ) VALUES (...) RETURNING id

3. Payları oluştur:
   SELECT calculate_and_create_group_shares(
       expenseId,
       groupId,
       currentUserId,
       amount,
       splitType
   )

4. Success:
   - Animasyonlu onay
   - "Harcama oluşturuldu! Bildiriler gönderiliyor..." mesajı
   - Sheet dismiss
   - GroupDetailView'a navigate (expenses tab)
```

---

#### 3.2. GroupExpenseDetailView (Grup Harcaması Detayı)

**TALIMÂT:**
```
NavigationStack içinde

1. HEADER SECTION:
   - Harcama açıklaması (büyük başlık)
   - Kategori ikonu ve ismi
   - Tarih
   - Toplam tutar (çok büyük, bold)
   - Currency
   - Edit/Delete buttons (lider ise)

2. LEADER INFO CARD:
   - "Harcamayı Yapan" başlığı
   - Lider avatarı (büyük)
   - Lider ismi
   - "Sen bu harcamayı yaptın" badge (eğer current user ise)
   - Liderin aldığı toplam ödeme: ₺X

3. SHARE DETAILS SECTION:
   - "Pay Dağılımı" başlığı
   - Split type badge (Eşit/Özel/Yüzde)
   - Total members count
   
   - Üye listesi:
     * SQL: SELECT ges.*, u.full_name, u.avatar_url FROM group_expense_shares ges JOIN users u ON ges.user_id = u.id WHERE ges.expense_id = expenseId ORDER BY ges.is_leader DESC, ges.payment_status
     
     * Her üye row:
       - Avatar
       - İsim
       - Pay tutarı
       - Status badge:
         * ÖDENDİ (yeşil checkmark) - payment_status = 'paid'
         * BEKLİYOR (sarı clock) - payment_status = 'pending'
         * İPTAL (kırmızı x) - payment_status = 'cancelled'
       - Ödeme tarihi (paid_at)
       
     * Current user'ın row'u highlight
     * Pending ise: "Payını Öde" butonu göster

4. PAYMENT SUMMARY CARD (Lider görüyorsa):
   - Toplanan: ₺X
   - Bekleyen: ₺Y
   - İptal: ₺Z
   - Progress bar (ödenen/toplam)

5. RECEIPT SECTION (varsa):
   - Receipt preview (thumbnail)
   - Tap → Full screen image viewer
   - Zoom, pan gestures
   - Share button

6. ADDITIONAL INFO:
   - Notes (varsa)
   - Location (varsa, harita preview)
   - Tags (chip list)
   - Created date
   - Last updated

7. ACTION BUTTONS:
   - Paylaş (share sheet)
   - Rapor Et (report issue)
   - İptal Et (lider ise, confirmation alert)

8. COMMENTS SECTION (Opsiyonel):
   - SQL: SELECT c.*, u.full_name, u.avatar_url FROM comments c JOIN users u ON c.user_id = u.id WHERE c.expense_id = expenseId ORDER BY c.created_at DESC
   
   - Yorum listesi
   - "Yorum Ekle" input + Send button
   - Real-time updates (Supabase Realtime)
```

---

### ✅ PHASE 4: BİLDİRİM SİSTEMİ UI - 3-4 saat

#### 4.1. NotificationsView (Bildirimler Sayfası)

**TALIMÂT:**
```
NavigationStack içinde

1. HEADER:
   - "Bildirimler" başlığı
   - "Tümünü Okundu İşaretle" butonu (sağ üst)
   - SQL: UPDATE notifications SET is_read = true WHERE user_id = currentUserId

2. FILTER TABS:
   - Tümü
   - Ödemeler
   - Grup Aktiviteleri
   - Sistem

3. NOTIFICATION LIST:
   - SQL: SELECT n.* FROM notifications n WHERE n.user_id = currentUserId ORDER BY n.created_at DESC LIMIT 50
   
   - Grouped by date (Bugün, Dün, Bu Hafta, vb.)
   
   - Her notification row:
     * Sol: Renkli ikon (type'a göre)
       - group_share_created → dollarsign.circle (kırmızı)
       - share_payment_received → checkmark.circle (yeşil)
       - all_shares_paid → party.popper (mor)
       - low_balance_warning → exclamationmark.triangle (sarı)
     
     * Merkez:
       - Title (bold)
       - Body (2 satır max, truncate)
       - Time ago
     
     * Sağ:
       - Unread indicator (mavi nokta)
       - Chevron
     
     * Background:
       - Unread: Hafif mavi tint
       - Read: Normal

   - Tap action:
     * Mark as read
     * Navigate to reference (action_url)
       - pay_share → PayGroupShareSheet
       - view_expense → GroupExpenseDetailView
       - open_wallet → WalletView

   - Swipe actions:
     * Delete (kırmızı)
     * Mark as read/unread

4. EMPTY STATE:
   - "Henüz bildiriminiz yok"
   - İkon: bell.slash
   - Açıklama mesajı

5. PULL TO REFRESH:
   - Real-time sync

6. BADGE UPDATE:
   - Tab bar badge: Unread count
   - App icon badge: Total unread
```

---

#### 4.2. Push Notification Handler

**TALIMÂT:**
```
AppDelegate veya App struct içinde

1. REGISTER FOR NOTIFICATIONS:
func application(_ application: UIApplication, didFinishLaunchingWithOptions...) {
    UNUserNotificationCenter.current().delegate = self
    requestNotificationPermission()
    registerForRemoteNotifications()
}

func requestNotificationPermission() {
    UNUserNotificationCenter.current().requestAuthorization(
        options: [.alert, .badge, .sound]
    ) { granted, error in
        if granted {
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
}

2. SAVE DEVICE TOKEN:
func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
    
    // Supabase'e kaydet
    Task {
        try await supabase.from("users")
            .update(["device_token": token])
            .eq("id", currentUserId)
            .execute()
    }
}

3. HANDLE NOTIFICATION:
func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) {
    let userInfo = response.notification.request.content.userInfo
    
    guard let notificationType = userInfo["type"] as? String,
          let referenceId = userInfo["reference_id"] as? String else {
        return
    }
    
    // Deep link navigation
    handleNotificationTap(type: notificationType, referenceId: referenceId)
}

func handleNotificationTap(type: String, referenceId: String) {
    switch type {
    case "group_share_created":
        // Navigate to PayGroupShareSheet
    case "share_payment_received":
        // Navigate to GroupExpenseDetailView
    case "all_shares_paid":
        // Navigate to GroupExpenseDetailView
    case "low_balance_warning":
        // Navigate to WalletView
    default:
        break
    }
}

4. FOREGROUND NOTIFICATION:
func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) -> UNNotificationPresentationOptions {
    return [.banner, .sound, .badge]
}
```

---

### ✅ PHASE 5: ANIMASYONLAR VE EFEKTLER - 3-4 saat

#### 5.1. Ödeme Başarılı Animasyonu

**TALIMÂT:**
```
PaymentSuccessView Component

1. LOTTIE ANIMATION (Alternatif: SwiftUI Animations):
   - Yeşil checkmark animasyonu
   - Circle expand effect
   - Confetti particles (rastgele renkler, yukarıdan düşen)
   - Duration: 2 saniye

2. İÇERİK:
   - "Ödeme Başarılı!" başlığı (fade in + scale)
   - Amount (büyük, yeşil, counter animation)
   - "Makbuz hazırlandı" mesajı
   - Timestamp

3. ACTION BUTTONS:
   - Makbuzu Görüntüle (primary)
   - Paylaş (secondary)
   - Kapat (text button)

4. AUTO DISMISS:
   - 3 saniye sonra otomatik kapat (opsiyonel)
   - User action varsa dismiss
```

**IMPLEMENTATION:**
```swift
struct PaymentSuccessView: View {
    let amount: Double
    let currency: String
    @State private var showContent = false
    @State private var counter: Double = 0
    
    var body: some View {
        ZStack {
            // Background blur
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Checkmark animation
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .scaleEffect(showContent ? 1 : 0)
                    
                    Image(systemName: "checkmark")
                        .font(.system(size: 60, weight: .bold))
                        .foregroundColor(.green)
                        .scaleEffect(showContent ? 1 : 0)
                }
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: showContent)
                
                VStack(spacing: 12) {
                    Text("Ödeme Başarılı!")
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    Text(String(format: "%.2f %@", counter, currency))
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.green)
                    
                    Text("Makbuz hazırlandı")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 20)
                
                HStack(spacing: 16) {
                    Button("Makbuzu Gör") { }
                        .buttonStyle(.borderedProminent)
                    
                    Button("Paylaş") { }
                        .buttonStyle(.bordered)
                }
                .opacity(showContent ? 1 : 0)
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(.systemBackground))
                    .shadow(radius: 20)
            )
            .padding()
            
            // Confetti
            ConfettiView()
        }
        .onAppear {
            showContent = true
            
            // Counter animation
            withAnimation(.easeOut(duration: 1.5)) {
                counter = amount
            }
        }
    }
}
```

---

#### 5.2. Bakiye Güncelleme Animasyonu

**TALIMÂT:**
```
WalletBalanceView Component

Bakiye değiştiğinde:
1. Eski bakiyeden yeni bakiyeye counter animation
2. Renk değişimi:
   - Artıyorsa: Yeşil glow effect
   - Azalıyorsa: Kırmızı glow effect
3. Pulse effect (1 kez)
4. Haptic feedback

Number Counter Animation:
- Duration: 1 saniye
- Easing: easeOut
- Decimal formatting (2 hane)
```

**IMPLEMENTATION:**
```swift
struct AnimatedBalanceText: View {
    let balance: Double
    let currency: String
    @State private var displayedBalance: Double = 0
    
    var body: some View {
        Text(String(format: "%.2f %@", displayedBalance, currency))
            .font(.system(size: 48, weight: .bold))
            .foregroundColor(.primary)
            .onChange(of: balance) { newValue in
                withAnimation(.easeOut(duration: 1.0)) {
                    displayedBalance = newValue
                }
                HapticManager.notification(type: newValue > displayedBalance ? .success : .warning)
            }
            .onAppear {
                displayedBalance = balance
            }
    }
}
```

---

#### 5.3. Kart Flip Animasyonu

**TALIMÂT:**
```
CreditCardView Component

3D flip animation (ön/arka):
- Tap to flip
- rotation3DEffect
- Front: Kart numarası, isim, son kullanma
- Back: CVV, magnetic strip

IMPLEMENTATION:
```swift
struct CreditCardView: View {
    let card: PaymentCard
    @State private var isFlipped = false
    
    var body: some View {
        ZStack {
            // Front
            CardFrontView(card: card)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isFlipped ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )
            
            // Back
            CardBackView(card: card)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isFlipped ? 0 : -180),
                    axis: (x: 0, y: 1, z: 0)
                )
        }
        .frame(width: 300, height: 180)
        .onTapGesture {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                isFlipped.toggle()
            }
        }
    }
}
```

---

#### 5.4. QR Tarama Animasyonu

**TALIMÂT:**
```
QRScannerOverlay Component

1. Tarama çerçevesi:
   - 4 köşede animated cornerlar
   - Pulse animation
   
2. Tarama çizgisi:
   - Dikey çizgi (yeşil gradient)
   - Yukarıdan aşağıya sweep
   - RepeatForever animation
   - Duration: 2 saniye

3. Başarılı tarama:
   - Çerçeve yeşile döner
   - Scale + glow effect
   - Checkmark appears
   - Haptic feedback
```

**IMPLEMENTATION:**
```swift
struct ScannerOverlay: View {
    @State private var scanLine: CGFloat = 0
    @State private var isScanning = true
    
    var body: some View {
        ZStack {
            // Frame corners
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.white, lineWidth: 4)
                .frame(width: 300, height: 300)
            
            // Scan line
            if isScanning {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, .green, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 300, height: 3)
                    .offset(y: scanLine)
                    .onAppear {
                        withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                            scanLine = 150
                        }
                    }
            }
        }
    }
}
```

---

### ✅ PHASE 6: TEST SENARYOLARI - 2-3# BillSplitr - Update & New Features Specification
## 💳 Dijital Cüzdan, Grup Ödeme Sistemi ve QR Ödeme Entegrasyonu

---

## 📋 YENİ ÖZELLİKLER ÖZET

Bu güncelleme ile BillSplitr'a şu özellikler ekleniyor:

1. **Dijital Cüzdan Sistemi** - Her kullanıcının bakiyesi olacak
2. **Demo Ödeme Sistemi** - Kart bilgisi girişi ve animasyonlu ödeme akışı
3. **QR Code Ödeme** - POS benzeri QR tarama ile ödeme
4. **Grup Liderliği** - Harcama sorumlusu (lider) ve otomatik pay hesaplama
5. **Grup Payı Ödeme** - Diğer üyelerin lidere ödeme yapması
6. **Gelişmiş Bildirim Sistemi** - Pay bildirimleri ve ödeme onayları
7. **Ana Sayfa Yeniden Tasarımı** - Merkezi ÖDE butonu ve bakiye gösterimi
8. **Ödeme Geçmişi ve Makbuz Sistemi** - Detaylı işlem takibi

---

## 🗄️ YENİ SUPABASE VERİTABANI ŞEMASI

### 1. WALLET TABLOSU (Dijital Cüzdan)

```sql
-- =====================================================
-- WALLET TABLOSU - Her kullanıcının bakiyesi
-- =====================================================
CREATE TABLE IF NOT EXISTS wallets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE UNIQUE,
    balance NUMERIC(18, 2) DEFAULT 0.00 NOT NULL,
    currency TEXT DEFAULT 'TRY',
    is_active BOOLEAN DEFAULT true,
    last_transaction_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT positive_balance CHECK (balance >= 0)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_wallets_user ON wallets(user_id);
CREATE INDEX IF NOT EXISTS idx_wallets_active ON wallets(is_active);

-- Trigger: User oluşturulduğunda otomatik wallet oluştur
CREATE OR REPLACE FUNCTION create_user_wallet()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO wallets (user_id, balance, currency)
    VALUES (NEW.id, 0.00, NEW.preferred_currency);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_create_user_wallet
AFTER INSERT ON users
FOR EACH ROW
EXECUTE FUNCTION create_user_wallet();
```

### 2. PAYMENT_CARDS TABLOSU (Demo Kart Bilgileri)

```sql
-- =====================================================
-- PAYMENT_CARDS TABLOSU - Kullanıcı kart bilgileri (DEMO)
-- =====================================================
CREATE TABLE IF NOT EXISTS payment_cards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    card_holder_name TEXT NOT NULL,
    card_number_masked TEXT NOT NULL, -- Son 4 hane: **** **** **** 1234
    card_type TEXT, -- visa, mastercard, amex
    expiry_month INTEGER NOT NULL,
    expiry_year INTEGER NOT NULL,
    is_default BOOLEAN DEFAULT false,
    card_color TEXT DEFAULT '#5B7FFF',
    nickname TEXT, -- "İş Kartım", "Biriktirme Kartı"
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_expiry_month CHECK (expiry_month >= 1 AND expiry_month <= 12),
    CONSTRAINT valid_expiry_year CHECK (expiry_year >= 2024)
);

-- Index
CREATE INDEX IF NOT EXISTS idx_payment_cards_user ON payment_cards(user_id);

-- Trigger: Yeni kart default ise diğerlerini false yap
CREATE OR REPLACE FUNCTION set_default_card()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.is_default = true THEN
        UPDATE payment_cards 
        SET is_default = false 
        WHERE user_id = NEW.user_id AND id != NEW.id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_default_card
BEFORE INSERT OR UPDATE ON payment_cards
FOR EACH ROW
WHEN (NEW.is_default = true)
EXECUTE FUNCTION set_default_card();
```

### 3. TRANSACTIONS TABLOSU (Tüm İşlemler)

```sql
-- =====================================================
-- TRANSACTIONS TABLOSU - Tüm para hareketleri
-- =====================================================
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    wallet_id UUID REFERENCES wallets(id) ON DELETE CASCADE,
    transaction_type TEXT NOT NULL, -- 'deposit', 'withdrawal', 'payment', 'refund', 'group_payment_received', 'group_share_paid'
    amount NUMERIC(18, 2) NOT NULL,
    currency TEXT DEFAULT 'TRY',
    description TEXT,
    reference_id UUID, -- expense_id, settlement_id, etc.
    reference_type TEXT, -- 'expense', 'settlement', 'top_up', 'group_share'
    status TEXT DEFAULT 'completed', -- 'pending', 'completed', 'failed', 'cancelled'
    payment_method TEXT, -- 'card', 'qr', 'wallet_balance', 'bank_transfer'
    card_id UUID REFERENCES payment_cards(id) ON DELETE SET NULL,
    metadata JSONB, -- Ek bilgiler (kart son 4 hane, QR code, etc.)
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT valid_amount CHECK (amount > 0)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_transactions_wallet ON transactions(wallet_id);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(transaction_type);
CREATE INDEX IF NOT EXISTS idx_transactions_status ON transactions(status);
CREATE INDEX IF NOT EXISTS idx_transactions_date ON transactions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_transactions_reference ON transactions(reference_id, reference_type);
```

### 4. GROUP_EXPENSE_SHARES TABLOSU (Grup Pay Detayları)

```sql
-- =====================================================
-- GROUP_EXPENSE_SHARES - Grup harcamalarında pay detayları
-- =====================================================
CREATE TABLE IF NOT EXISTS group_expense_shares (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    expense_id UUID REFERENCES expenses(id) ON DELETE CASCADE,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    share_amount NUMERIC(18, 2) NOT NULL,
    is_leader BOOLEAN DEFAULT false, -- Harcamayı yapan kişi
    payment_status TEXT DEFAULT 'pending', -- 'pending', 'paid', 'cancelled'
    paid_at TIMESTAMP WITH TIME ZONE,
    transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
    reminder_sent_at TIMESTAMP WITH TIME ZONE,
    reminder_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_share_amount CHECK (share_amount > 0),
    UNIQUE(expense_id, user_id)
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_group_shares_expense ON group_expense_shares(expense_id);
CREATE INDEX IF NOT EXISTS idx_group_shares_user ON group_expense_shares(user_id);
CREATE INDEX IF NOT EXISTS idx_group_shares_status ON group_expense_shares(payment_status);
CREATE INDEX IF NOT EXISTS idx_group_shares_leader ON group_expense_shares(is_leader);
```

### 5. QR_PAYMENTS TABLOSU (QR Ödemeler)

```sql
-- =====================================================
-- QR_PAYMENTS - QR kod ile yapılan ödemeler
-- =====================================================
CREATE TABLE IF NOT EXISTS qr_payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    qr_code TEXT UNIQUE NOT NULL,
    merchant_name TEXT NOT NULL,
    merchant_id TEXT,
    amount NUMERIC(18, 2) NOT NULL,
    currency TEXT DEFAULT 'TRY',
    description TEXT,
    transaction_id UUID REFERENCES transactions(id) ON DELETE SET NULL,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    status TEXT DEFAULT 'pending', -- 'pending', 'scanned', 'completed', 'expired', 'cancelled'
    expires_at TIMESTAMP WITH TIME ZONE,
    scanned_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_qr_payments_code ON qr_payments(qr_code);
CREATE INDEX IF NOT EXISTS idx_qr_payments_user ON qr_payments(user_id);
CREATE INDEX IF NOT EXISTS idx_qr_payments_status ON qr_payments(status);
```

### 6. PAYMENT_RECEIPTS TABLOSU (Makbuzlar)

```sql
-- =====================================================
-- PAYMENT_RECEIPTS - Ödeme makbuzları
-- =====================================================
CREATE TABLE IF NOT EXISTS payment_receipts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    transaction_id UUID REFERENCES transactions(id) ON DELETE CASCADE,
    receipt_number TEXT UNIQUE NOT NULL,
    receipt_url TEXT,
    amount NUMERIC(18, 2) NOT NULL,
    currency TEXT DEFAULT 'TRY',
    merchant_info JSONB, -- {name, address, tax_number, etc.}
    payment_details JSONB, -- {card_last4, payment_method, etc.}
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_receipts_transaction ON payment_receipts(transaction_id);
CREATE INDEX IF NOT EXISTS idx_receipts_number ON payment_receipts(receipt_number);

-- Function: Otomatik makbuz numarası oluştur
CREATE OR REPLACE FUNCTION generate_receipt_number()
RETURNS TEXT AS $$
BEGIN
    RETURN 'RCP' || TO_CHAR(NOW(), 'YYYYMMDD') || LPAD(NEXTVAL('receipt_sequence')::TEXT, 6, '0');
END;
$$ LANGUAGE plpgsql;

CREATE SEQUENCE IF NOT EXISTS receipt_sequence START 1;
```

---

## 🔄 MEVCUT TABLOLARDA DEĞİŞİKLİKLER

### EXPENSES Tablosu Güncellemeleri

```sql
-- =====================================================
-- EXPENSES TABLOSU - Yeni alanlar ekle
-- =====================================================
ALTER TABLE expenses 
ADD COLUMN IF NOT EXISTS is_group_expense BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS leader_id UUID REFERENCES users(id) ON DELETE SET NULL,
ADD COLUMN IF NOT EXISTS split_type TEXT DEFAULT 'equal', -- 'equal', 'percentage', 'custom', 'full'
ADD COLUMN IF NOT EXISTS auto_calculate_shares BOOLEAN DEFAULT true,
ADD COLUMN IF NOT EXISTS all_shares_paid BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS payment_deadline DATE;

-- Index
CREATE INDEX IF NOT EXISTS idx_expenses_leader ON expenses(leader_id);
CREATE INDEX IF NOT EXISTS idx_expenses_group_type ON expenses(is_group_expense);
```

### NOTIFICATIONS Tablosu Güncellemeleri

```sql
-- =====================================================
-- NOTIFICATIONS TABLOSU - Yeni tipler ekle
-- =====================================================
ALTER TABLE notifications
ADD COLUMN IF NOT EXISTS action_url TEXT,
ADD COLUMN IF NOT EXISTS action_type TEXT, -- 'pay_share', 'view_expense', 'open_wallet', etc.
ADD COLUMN IF NOT EXISTS priority TEXT DEFAULT 'normal'; -- 'low', 'normal', 'high', 'urgent'

-- Notification templates için yeni tablo
CREATE TABLE IF NOT EXISTS notification_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    template_key TEXT UNIQUE NOT NULL,
    title_template TEXT NOT NULL,
    body_template TEXT NOT NULL,
    action_type TEXT,
    priority TEXT DEFAULT 'normal',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Örnek template'ler
INSERT INTO notification_templates (template_key, title_template, body_template, action_type, priority) VALUES
('group_share_created', 'Yeni Grup Harcaması', '{leader_name} tarafından {group_name} grubunda {total_amount} {currency} harcandı. Senin payın {share_amount} {currency}', 'pay_share', 'high'),
('share_payment_received', 'Ödeme Alındı', '{payer_name} payını ödedi. Bakiyeniz +{amount} {currency}', 'view_expense', 'normal'),
('all_shares_paid', 'Tüm Paylar Ödendi', '{group_name} grubundaki {expense_description} harcamasının tüm payları ödendi!', 'view_expense', 'normal'),
('payment_reminder', 'Ödeme Hatırlatması', '{group_name} grubunda {share_amount} {currency} ödenmemiş payınız var', 'pay_share', 'high'),
('low_balance_warning', 'Düşük Bakiye Uyarısı', 'Cüzdan bakiyeniz {balance} {currency} seviyesine düştü', 'open_wallet', 'normal');
```

---

## 📊 SQL FONKSİYONLAR VE TRİGGERLAR

### 1. Grup Paylarını Otomatik Hesaplama

```sql
-- =====================================================
-- FUNCTION: Grup paylarını hesapla ve oluştur
-- =====================================================
CREATE OR REPLACE FUNCTION calculate_and_create_group_shares(
    p_expense_id UUID,
    p_group_id UUID,
    p_leader_id UUID,
    p_total_amount NUMERIC(18,2),
    p_split_type TEXT DEFAULT 'equal'
)
RETURNS VOID AS $$
DECLARE
    v_member_count INTEGER;
    v_base_share NUMERIC(18,2);
    v_remainder NUMERIC(18,2);
    v_member RECORD;
    v_share_amount NUMERIC(18,2);
    v_last_member_id UUID;
BEGIN
    -- Grup üye sayısını al
    SELECT COUNT(*) INTO v_member_count
    FROM group_members
    WHERE group_id = p_group_id;

    -- Eşit bölme için temel payı hesapla
    IF p_split_type = 'equal' THEN
        v_base_share := FLOOR((p_total_amount / v_member_count) * 100) / 100;
        v_remainder := p_total_amount - (v_base_share * v_member_count);
        
        -- Her üye için pay oluştur
        FOR v_member IN 
            SELECT user_id FROM group_members WHERE group_id = p_group_id
        LOOP
            v_share_amount := v_base_share;
            v_last_member_id := v_member.user_id;
            
            INSERT INTO group_expense_shares (
                expense_id,
                user_id,
                share_amount,
                is_leader,
                payment_status
            ) VALUES (
                p_expense_id,
                v_member.user_id,
                v_share_amount,
                v_member.user_id = p_leader_id,
                CASE WHEN v_member.user_id = p_leader_id THEN 'paid' ELSE 'pending' END
            );
        END LOOP;
        
        -- Kalanı son üyeye ekle (rounding hatası için)
        IF v_remainder > 0 THEN
            UPDATE group_expense_shares
            SET share_amount = share_amount + v_remainder
            WHERE expense_id = p_expense_id AND user_id = v_last_member_id;
        END IF;
    END IF;
END;
$$ LANGUAGE plpgsql;
```

### 2. Pay Ödemesi İşlemi

```sql
-- =====================================================
-- FUNCTION: Grup payını öde ve bakiyeleri güncelle
-- =====================================================
CREATE OR REPLACE FUNCTION pay_group_share(
    p_share_id UUID,
    p_payment_method TEXT DEFAULT 'wallet_balance',
    p_card_id UUID DEFAULT NULL
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    transaction_id UUID,
    new_balance NUMERIC(18,2)
) AS $$
DECLARE
    v_share RECORD;
    v_payer_wallet_id UUID;
    v_leader_wallet_id UUID;
    v_payer_balance NUMERIC(18,2);
    v_transaction_id UUID;
    v_new_balance NUMERIC(18,2);
BEGIN
    -- Share bilgilerini al
    SELECT 
        ges.*,
        e.leader_id,
        e.description as expense_description,
        g.name as group_name
    INTO v_share
    FROM group_expense_shares ges
    JOIN expenses e ON ges.expense_id = e.id
    JOIN groups g ON e.group_id = g.id
    WHERE ges.id = p_share_id AND ges.payment_status = 'pending';

    IF NOT FOUND THEN
        RETURN QUERY SELECT false, 'Pay bulunamadı veya zaten ödendi', NULL::UUID, 0::NUMERIC(18,2);
        RETURN;
    END IF;

    -- Wallet'ları al
    SELECT id, balance INTO v_payer_wallet_id, v_payer_balance
    FROM wallets WHERE user_id = v_share.user_id;

    SELECT id INTO v_leader_wallet_id
    FROM wallets WHERE user_id = v_share.leader_id;

    -- Bakiye kontrolü
    IF v_payer_balance < v_share.share_amount THEN
        RETURN QUERY SELECT false, 'Yetersiz bakiye', NULL::UUID, v_payer_balance;
        RETURN;
    END IF;

    -- Transaction başlat (atomic operation)
    BEGIN
        -- 1. Ödeyenin bakiyesinden düş
        UPDATE wallets
        SET balance = balance - v_share.share_amount,
            last_transaction_at = NOW(),
            updated_at = NOW()
        WHERE id = v_payer_wallet_id;

        -- 2. Ödeyenin transaction kaydı
        INSERT INTO transactions (
            wallet_id,
            transaction_type,
            amount,
            description,
            reference_id,
            reference_type,
            status,
            payment_method,
            card_id,
            metadata,
            completed_at
        ) VALUES (
            v_payer_wallet_id,
            'group_share_paid',
            v_share.share_amount,
            'Grup payı ödemesi: ' || v_share.expense_description,
            v_share.expense_id,
            'expense',
            'completed',
            p_payment_method,
            p_card_id,
            jsonb_build_object(
                'group_name', v_share.group_name,
                'leader_id', v_share.leader_id,
                'share_id', p_share_id
            ),
            NOW()
        ) RETURNING id INTO v_transaction_id;

        -- 3. Liderin bakiyesine ekle
        UPDATE wallets
        SET balance = balance + v_share.share_amount,
            last_transaction_at = NOW(),
            updated_at = NOW()
        WHERE id = v_leader_wallet_id;

        -- 4. Liderin transaction kaydı
        INSERT INTO transactions (
            wallet_id,
            transaction_type,
            amount,
            description,
            reference_id,
            reference_type,
            status,
            metadata,
            completed_at
        ) VALUES (
            v_leader_wallet_id,
            'group_payment_received',
            v_share.share_amount,
            'Grup payı alındı: ' || v_share.expense_description,
            v_share.expense_id,
            'expense',
            'completed',
            jsonb_build_object(
                'group_name', v_share.group_name,
                'payer_id', v_share.user_id,
                'share_id', p_share_id
            ),
            NOW()
        );

        -- 5. Share durumunu güncelle
        UPDATE group_expense_shares
        SET payment_status = 'paid',
            paid_at = NOW(),
            transaction_id = v_transaction_id,
            updated_at = NOW()
        WHERE id = p_share_id;

        -- 6. Yeni bakiyeyi al
        SELECT balance INTO v_new_balance FROM wallets WHERE id = v_payer_wallet_id;

        -- 7. Tüm paylar ödendi mi kontrol et
        PERFORM check_all_shares_paid(v_share.expense_id);

        RETURN QUERY SELECT true, 'Ödeme başarılı', v_transaction_id, v_new_balance;

    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT false, 'Ödeme işlemi başarısız: ' || SQLERRM, NULL::UUID, v_payer_balance;
    END;
END;
$$ LANGUAGE plpgsql;
```

### 3. Tüm Payların Ödenip Ödenmediğini Kontrol Etme

```sql
-- =====================================================
-- FUNCTION: Tüm paylar ödendi mi kontrol et
-- =====================================================
CREATE OR REPLACE FUNCTION check_all_shares_paid(p_expense_id UUID)
RETURNS VOID AS $$
DECLARE
    v_pending_count INTEGER;
    v_expense RECORD;
BEGIN
    -- Ödenmemiş pay var mı?
    SELECT COUNT(*) INTO v_pending_count
    FROM group_expense_shares
    WHERE expense_id = p_expense_id AND payment_status = 'pending';

    IF v_pending_count = 0 THEN
        -- Expense'i güncelle
        UPDATE expenses
        SET all_shares_paid = true,
            is_settled = true,
            updated_at = NOW()
        WHERE id = p_expense_id;

        -- Expense bilgilerini al
        SELECT e.*, g.name as group_name
        INTO v_expense
        FROM expenses e
        JOIN groups g ON e.group_id = g.id
        WHERE e.id = p_expense_id;

        -- Aktivite oluştur
        INSERT INTO activities (
            group_id,
            activity_type,
            reference_id,
            reference_type,
            title,
            description,
            metadata
        ) VALUES (
            v_expense.group_id,
            'expense_fully_paid',
            p_expense_id,
            'expense',
            'Harcama Tamamlandı',
            v_expense.description || ' - Tüm paylar ödendi',
            jsonb_build_object(
                'amount', v_expense.amount,
                'currency', v_expense.currency
            )
        );

        -- Lidere bildirim gönder
        INSERT INTO notifications (
            user_id,
            title,
            body,
            type,
            reference_id,
            reference_type,
            priority
        ) VALUES (
            v_expense.leader_id,
            'Tüm Paylar Ödendi',
            v_expense.group_name || ' grubundaki ' || v_expense.description || ' harcamasının tüm payları ödendi!',
            'all_shares_paid',
            p_expense_id,
            'expense',
            'normal'
        );
    END IF;
END;
$$ LANGUAGE plpgsql;
```

### 4. Bakiye Ekleme (Para Yükleme)

```sql
-- =====================================================
-- FUNCTION: Cüzdana bakiye ekle
-- =====================================================
CREATE OR REPLACE FUNCTION add_wallet_balance(
    p_user_id UUID,
    p_amount NUMERIC(18,2),
    p_payment_method TEXT DEFAULT 'card',
    p_card_id UUID DEFAULT NULL,
    p_description TEXT DEFAULT 'Bakiye yükleme'
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    transaction_id UUID,
    new_balance NUMERIC(18,2)
) AS $$
DECLARE
    v_wallet_id UUID;
    v_transaction_id UUID;
    v_new_balance NUMERIC(18,2);
BEGIN
    -- Wallet ID'sini al
    SELECT id INTO v_wallet_id FROM wallets WHERE user_id = p_user_id;

    IF NOT FOUND THEN
        RETURN QUERY SELECT false, 'Cüzdan bulunamadı', NULL::UUID, 0::NUMERIC(18,2);
        RETURN;
    END IF;

    BEGIN
        -- Bakiyeyi artır
        UPDATE wallets
        SET balance = balance + p_amount,
            last_transaction_at = NOW(),
            updated_at = NOW()
        WHERE id = v_wallet_id
        RETURNING balance INTO v_new_balance;

        -- Transaction kaydı oluştur
        INSERT INTO transactions (
            wallet_id,
            transaction_type,
            amount,
            description,
            status,
            payment_method,
            card_id,
            completed_at
        ) VALUES (
            v_wallet_id,
            'deposit',
            p_amount,
            p_description,
            'completed',
            p_payment_method,
            p_card_id,
            NOW()
        ) RETURNING id INTO v_transaction_id;

        RETURN QUERY SELECT true, 'Bakiye eklendi', v_transaction_id, v_new_balance;

    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT false, 'İşlem başarısız: ' || SQLERRM, NULL::UUID, 0::NUMERIC(18,2);
    END;
END;
$$ LANGUAGE plpgsql;
```

### 5. QR Ödeme İşlemi

```sql
-- =====================================================
-- FUNCTION: QR kod ile ödeme yap
-- =====================================================
CREATE OR REPLACE FUNCTION process_qr_payment(
    p_qr_code TEXT,
    p_user_id UUID,
    p_create_group_expense BOOLEAN DEFAULT false,
    p_group_id UUID DEFAULT NULL
)
RETURNS TABLE (
    success BOOLEAN,
    message TEXT,
    transaction_id UUID,
    receipt_id UUID
) AS $$
DECLARE
    v_qr_payment RECORD;
    v_wallet_id UUID;
    v_balance NUMERIC(18,2);
    v_transaction_id UUID;
    v_receipt_id UUID;
    v_expense_id UUID;
BEGIN
    -- QR bilgilerini al
    SELECT * INTO v_qr_payment
    FROM qr_payments
    WHERE qr_code = p_qr_code AND status = 'pending';

    IF NOT FOUND THEN
        RETURN QUERY SELECT false, 'Geçersiz veya süresi dolmuş QR kod', NULL::UUID, NULL::UUID;
        RETURN;
    END IF;

    -- Wallet kontrol
    SELECT id, balance INTO v_wallet_id, v_balance
    FROM wallets WHERE user_id = p_user_id;

    IF v_balance < v_qr_payment.amount THEN
        RETURN QUERY SELECT false, 'Yetersiz bakiye', NULL::UUID, NULL::UUID;
        RETURN;
    END IF;

    BEGIN
        -- Bakiyeden düş
        UPDATE wallets
        SET balance = balance - v_qr_payment.amount,
            last_transaction_at = NOW()
        WHERE id = v_wallet_id;

        -- Transaction oluştur
        INSERT INTO transactions (
            wallet_id,
            transaction_type,
            amount,
            currency,
            description,
            reference_id,
            reference_type,
            status,
            payment_method,
            metadata,
            completed_at
        ) VALUES (
            v_wallet_id,
            'payment',
            v_qr_payment.amount,
            v_qr_payment.currency,
            'QR Ödeme: ' || v_qr_payment.merchant_name,
            v_qr_payment.id,
            'qr_payment',
            'completed',
            'qr',
            jsonb_build_object(
                'merchant_name', v_qr_payment.merchant_name,
                'merchant_id', v_qr_payment.merchant_id,
                'qr_code', p_qr_code
            ),
            NOW()
        ) RETURNING id INTO v_transaction_id;

        -- QR ödeme durumunu güncelle
        UPDATE qr_payments
        SET status = 'completed',
            transaction_id = v_transaction_id,
            user_id = p_user_id,
            scanned_at = NOW(),
            completed_at = NOW()
        WHERE id = v_qr_payment.id;

        -- Makbuz oluştur
        INSERT INTO payment_receipts (
            transaction_id,
            receipt_number,
            amount,
            currency,
            merchant_info,
            payment_details
        ) VALUES (
            v_transaction_id,
            generate_receipt_number(),
            v_qr_payment.amount,
            v_qr_payment.currency,
            jsonb_build_object(
                'name', v_qr_payment.merchant_name,
                'merchant_id', v_qr_payment.merchant_id
            ),
            jsonb_build_object(
                'payment_method', 'qr',
                'qr_code', p_qr_code
            )
        ) RETURNING id INTO v_receipt_id;

        -- Grup harcaması oluştur (isteğe bağlı)
        IF p_create_group_expense AND p_group_id IS NOT NULL THEN
            INSERT INTO expenses (
                group_id,
                paid_by,
                leader_id,
                amount,
                currency,
                description,
                category,
                expense_date,
                is_group_expense,
                split_type
            ) VALUES (
                p_group_id,
                p_user_id,
                p_user_id,
                v_qr_payment.amount,
                v_qr_payment.currency,
                v_qr_payment.merchant_name || ' - QR Ödeme',
                'other',
                CURRENT_DATE,
                true,
                'equal'
            ) RETURNING id INTO v_expense_id;

            -- Payları hesapla ve oluştur
            PERFORM calculate_and_create_group_shares(
                v_expense_id,
                p_group_id,
                p_user_id,
                v_qr_payment.amount,
                'equal'
            );
        END IF;

        RETURN QUERY SELECT true, 'Ödeme başarılı', v_transaction_id, v_receipt_id;

    EXCEPTION WHEN OTHERS THEN
        RETURN QUERY SELECT false, 'Ödeme işlemi başarısız: ' || SQLERRM, NULL::UUID, NULL::UUID;
    END;
END;
$ LANGUAGE plpgsql;
```

### 6. Demo QR Kod Oluşturma

```sql
-- =====================================================
-- FUNCTION: Demo QR kodu oluştur (Test için)
-- =====================================================
CREATE OR REPLACE FUNCTION generate_demo_qr_payment(
    p_merchant_name TEXT,
    p_amount NUMERIC(18,2),
    p_currency TEXT DEFAULT 'TRY'
)
RETURNS TEXT AS $
DECLARE
    v_qr_code TEXT;
BEGIN
    -- Benzersiz QR kod oluştur
    v_qr_code := 'QR' || TO_CHAR(NOW(), 'YYYYMMDDHH24MISS') || LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
    
    INSERT INTO qr_payments (
        qr_code,
        merchant_name,
        merchant_id,
        amount,
        currency,
        description,
        status,
        expires_at
    ) VALUES (
        v_qr_code,
        p_merchant_name,
        'DEMO_' || FLOOR(RANDOM() * 1000000),
        p_amount,
        p_currency,
        'Demo ödeme',
        'pending',
        NOW() + INTERVAL '15 minutes'
    );
    
    RETURN v_qr_code;
END;
$ LANGUAGE plpgsql;
```

---

## 🔔 BİLDİRİM SİSTEMİ TRİGGERLARI

### 1. Grup Payı Oluşturulduğunda Bildirim

```sql
-- =====================================================
-- TRIGGER: Grup payı oluşturulduğunda üyelere bildirim gönder
-- =====================================================
CREATE OR REPLACE FUNCTION notify_group_share_created()
RETURNS TRIGGER AS $
DECLARE
    v_expense RECORD;
    v_leader RECORD;
BEGIN
    -- Sadece lider olmayanlar için bildirim (lider zaten ödeme yaptı)
    IF NEW.is_leader = false THEN
        -- Expense ve lider bilgilerini al
        SELECT 
            e.*,
            g.name as group_name,
            u.full_name as leader_name
        INTO v_expense
        FROM expenses e
        JOIN groups g ON e.group_id = g.id
        JOIN users u ON e.leader_id = u.id
        WHERE e.id = NEW.expense_id;

        -- Bildirim oluştur
        INSERT INTO notifications (
            user_id,
            title,
            body,
            type,
            reference_id,
            reference_type,
            action_url,
            action_type,
            priority,
            metadata
        ) VALUES (
            NEW.user_id,
            'Yeni Grup Harcaması',
            v_expense.leader_name || ' tarafından ' || v_expense.group_name || ' grubunda ' || 
            v_expense.amount || ' ' || v_expense.currency || ' harcandı. Senin payın ' || 
            NEW.share_amount || ' ' || v_expense.currency,
            'group_share_created',
            NEW.expense_id,
            'expense',
            '/expenses/' || NEW.expense_id,
            'pay_share',
            'high',
            jsonb_build_object(
                'expense_id', NEW.expense_id,
                'share_id', NEW.id,
                'share_amount', NEW.share_amount,
                'group_name', v_expense.group_name,
                'leader_name', v_expense.leader_name
            )
        );
    END IF;

    RETURN NEW;
END;
$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_notify_group_share_created
AFTER INSERT ON group_expense_shares
FOR EACH ROW
EXECUTE FUNCTION notify_group_share_created();
```

### 2. Pay Ödendiğinde Lidere Bildirim

```sql
-- =====================================================
-- TRIGGER: Pay ödendiğinde lidere bildirim gönder
-- =====================================================
CREATE OR REPLACE FUNCTION notify_share_payment_received()
RETURNS TRIGGER AS $
DECLARE
    v_expense RECORD;
    v_payer RECORD;
BEGIN
    IF NEW.payment_status = 'paid' AND OLD.payment_status = 'pending' THEN
        -- Expense ve ödeme yapan kişi bilgilerini al
        SELECT 
            e.*,
            g.name as group_name
        INTO v_expense
        FROM expenses e
        JOIN groups g ON e.group_id = g.id
        WHERE e.id = NEW.expense_id;

        SELECT full_name INTO v_payer
        FROM users WHERE id = NEW.user_id;

        -- Lidere bildirim gönder
        INSERT INTO notifications (
            user_id,
            title,
            body,
            type,
            reference_id,
            reference_type,
            action_url,
            action_type,
            priority,
            metadata
        ) VALUES (
            v_expense.leader_id,
            'Grup Payı Ödendi',
            v_payer || ' payını ödedi. Bakiyeniz +' || NEW.share_amount || ' ' || v_expense.currency,
            'share_payment_received',
            NEW.expense_id,
            'expense',
            '/expenses/' || NEW.expense_id,
            'view_expense',
            'normal',
            jsonb_build_object(
                'payer_id', NEW.user_id,
                'payer_name', v_payer,
                'amount', NEW.share_amount,
                'group_name', v_expense.group_name
            )
        );
    END IF;

    RETURN NEW;
END;
$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_notify_share_payment_received
AFTER UPDATE ON group_expense_shares
FOR EACH ROW
WHEN (NEW.payment_status = 'paid' AND OLD.payment_status = 'pending')
EXECUTE FUNCTION notify_share_payment_received();
```

### 3. Düşük Bakiye Uyarısı

```sql
-- =====================================================
-- TRIGGER: Bakiye belirli seviyenin altına düştüğünde uyar
-- =====================================================
CREATE OR REPLACE FUNCTION check_low_balance()
RETURNS TRIGGER AS $
DECLARE
    v_threshold NUMERIC(18,2) := 50.00; -- Minimum bakiye eşiği
BEGIN
    IF NEW.balance < v_threshold AND OLD.balance >= v_threshold THEN
        INSERT INTO notifications (
            user_id,
            title,
            body,
            type,
            action_url,
            action_type,
            priority
        ) VALUES (
            NEW.user_id,
            'Düşük Bakiye Uyarısı',
            'Cüzdan bakiyeniz ' || NEW.balance || ' ' || NEW.currency || ' seviyesine düştü',
            'low_balance_warning',
            '/wallet',
            'open_wallet',
            'normal'
        );
    END IF;

    RETURN NEW;
END;
$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_low_balance
AFTER UPDATE ON wallets
FOR EACH ROW
WHEN (NEW.balance < OLD.balance)
EXECUTE FUNCTION check_low_balance();
```

---

## 📱 YENİ UI EKRANLARI VE COMPONENT'LER - TO-DO LİSTESİ

### ✅ PHASE 1: WALLET (Dijital Cüzdan) - 6-7 saat

#### 1.1. WalletView (Ana Cüzdan Sayfası)

**TALIMÂT:**
```
Ana Sayfa Tab Bar'a yeni tab ekle:
- Tab başlığı: "Cüzdan"
- Ikon: creditcard.fill
- Badge: Düşük bakiye uyarısı varsa kırmızı nokta

WalletView içeriği:

1. HEADER CARD (Glassmorphism - Büyük):
   - SQL: SELECT * FROM wallets WHERE user_id = currentUserId
   - Bakiye gösterimi (büyük font, bold)
   - Para birimi
   - Son işlem tarihi
   - "Bakiye Ekle" butonu (primary)
   - "Geçmiş" butonu (outline)
   - Göz ikonu (bakiyeyi gizle/göster toggle)

2. QUICK ACTIONS (3 Buton - Horizontal):
   - Para Yükle (arrow.up.circle.fill - yeşil)
   - Para Çek (arrow.down.circle.fill - kırmızı)
   - Transfer (arrow.left.arrow.right.circle.fill - mavi)

3. PAYMENT CARDS SECTION:
   - SQL: SELECT * FROM payment_cards WHERE user_id = currentUserId ORDER BY is_default DESC
   - Horizontal ScrollView
   - Her kart 300x180 boyutunda (3D efekt)
   - Kart üzerinde:
     * Kart tipi logosu (Visa/Mastercard)
     * Masked numara (**** **** **** 1234)
     * İsim
     * Son kullanma tarihi
     * Default badge (varsa)
   - "+" butonu (AddCardSheet açılsın)
   - Long press → Context Menu (Edit, Remove, Set Default)

4. RECENT TRANSACTIONS (Son 10 İşlem):
   - SQL: SELECT t.*, pc.card_number_masked FROM transactions t LEFT JOIN payment_cards pc ON t.card_id = pc.id WHERE t.wallet_id = (SELECT id FROM wallets WHERE user_id = currentUserId) ORDER BY t.created_at DESC LIMIT 10
   - List şeklinde
   - Her transaction row:
     * Sol: Renkli ikon (transaction_type'a göre)
     * Merkez: Description + Zaman damgası
     * Sağ: Tutar (+ yeşil, - kırmızı)
   - Tap → TransactionDetailSheet
   - "Tümünü Gör" butonu → TransactionHistoryView

5. FLOATING ACTION BUTTON:
   - Sağ alt köşe
   - Tap → Add Money Sheet
```

**ANIMASYONLAR:**
```
- Kart swipe animasyonu (horizontal scroll smooth)
- Bakiye değişiminde number counter animasyonu
- Transaction list'e yeni item eklenince fade in + slide
- Bakiye eklenince/çekilince confetti animasyonu (success)
```

**EMPTY STATE:**
```
- Kart yoksa: "Henüz kart eklemediniz" + "Kart Ekle" butonu
- Transaction yoksa: "Henüz işlem yapılmadı" mesajı
```

---

#### 1.2. AddCardSheet (Kart Ekleme Modal)

**TALIMÂT:**
```
Sheet Modal (Full screen - drag to dismiss)

Form Fields (Multi-step):

STEP 1: Kart Bilgileri
- Card Number TextField:
  * 16 haneli
  * Otomatik format (4-4-4-4)
  * Real-time validation
  * Kart tipi otomatik algılama (Visa/Mastercard/Amex)
- Card Holder Name TextField:
  * Büyük harf
  * Sadece harf ve boşluk
- Expiry Date Picker:
  * Ay/Yıl
  * Dropdown veya wheel picker
- CVV TextField:
  * 3-4 hane
  * Secure entry
  * Tooltip: "Kartınızın arkasındaki 3 haneli kod"

STEP 2: Kart Detayları
- Nickname TextField (opsiyonel):
  * Placeholder: "İş Kartım", "Biriktirme"
- Color Picker:
  * 8 renk seçeneği
  * Preview card rengi değişsin
- Set as Default Toggle

STEP 3: Önizleme ve Onay
- 3D kart önizleme (flip animasyonu ile ön/arka)
- Tüm bilgileri göster
- "Kartı Kaydet" butonu

SQL İşlem:
INSERT INTO payment_cards (
    user_id, 
    card_holder_name, 
    card_number_masked, 
    card_type, 
    expiry_month, 
    expiry_year, 
    is_default, 
    card_color, 
    nickname
) VALUES (...)

Success:
- Animasyonlu onay ekranı
- "Kart başarıyla eklendi" mesajı
- Sheet dismiss
- WalletView refresh
```

**GÜVENLİK NOTU:**
```
⚠️ DEMO UYGULAMASI İÇİN:
- Gerçek kart bilgilerini ASLA saklamayın
- Sadece masked numara (son 4 hane) kaydedin
- CVV'yi hiçbir zaman veritabanına yazmayın
- Production'da PCI DSS uyumlu gateway kullanın

Demo için valid test kartları:
- Visa: 4242 4242 4242 4242
- Mastercard: 5555 5555 5555 4444
- Amex: 3782 822463 10005
```

---

#### 1.3. AddMoneySheet (Bakiye Yükleme)

**TALIMÂT:**
```
Sheet Modal (Medium detent)

1. AMOUNT INPUT SECTION:
   - Büyük amount TextField (merkez, number pad)
   - Currency selector
   - Hazır tutarlar (Quick buttons):
     * 50 TL
     * 100 TL
     * 250 TL
     * 500 TL
     * 1000 TL

2. PAYMENT METHOD SELECTION:
   - Kayıtlı kartlar listesi (radio button)
   - "Yeni Kart Ekle" butonu

3. CONFIRM BUTTON:
   - "Bakiye Ekle" (disabled until valid)
   - Tap edilince:
     1. Loading state göster
     2. SQL: SELECT * FROM add_wallet_balance(currentUserId, amount, 'card', selectedCardId)
     3. Success animation
     4. Confetti effect
     5. Toast: "₺X bakiyeniz yüklendi"
     6. Sheet dismiss
     7. WalletView refresh

Demo Ödeme Simulasyonu:
- 2 saniye loading
- Random success/failure (demo için %100 success)
- Animasyonlu onay ekranı
```

---

#### 1.4. TransactionHistoryView (İşlem Geçmişi)

**TALIMÂT:**
```
NavigationStack içinde

1. FILTER BAR:
   - Date range picker
   - Transaction type filter (dropdown):
     * Tümü
     * Para Yükleme
     * Ödemeler
     * Grup Payları
     * Para Çekme
   - Sort: Date / Amount

2. GROUPED LIST (by date):
   - SQL: SELECT t.*, pc.card_number_masked, pc.card_type FROM transactions t LEFT JOIN payment_cards pc ON t.card_id = pc.id WHERE t.wallet_id = (SELECT id FROM wallets WHERE user_id = currentUserId) ORDER BY t.created_at DESC
   - Section başlıkları: Bugün, Dün, Bu Hafta, Bu Ay, Geçmiş
   - Her transaction row:
     * Sol: Ikon + Kart logosu (varsa)
     * Merkez: Description + Zaman + Payment method
     * Sağ: Tutar (+ yeşil, - kırmızı)
     * Status badge (pending/completed/failed)
   - Tap → TransactionDetailSheet
   - Swipe → Context Menu (Share Receipt, Report Issue)

3. STATISTICS CARD (Top):
   - Bu ayki toplam harcama
   - En çok harcama kategorisi
   - Ortalama işlem tutarı
   - Mini bar chart (7 günlük trend)

4. EXPORT BUTTON:
   - CSV export
   - PDF export
   - Share sheet

PAGINATION:
- Infinite scroll
- Her sayfada 20 transaction
- hasMore kontrolü
```

---

#### 1.5. TransactionDetailSheet (İşlem Detayı)

**TALIMÂT:**
```
Sheet Modal (Medium detent)

İçerik:
1. HEADER:
   - Transaction type ikonu (büyük, renkli)
   - Status badge
   - Tutar (büyük font)

2. DETAILS SECTION:
   - Transaction ID (copy butonu)
   - Date & Time
   - Payment Method
   - Kart bilgisi (varsa, masked)
   - Description
   - Reference (expense_id, settlement_id varsa link)

3. RECEIPT SECTION (varsa):
   - SQL: SELECT * FROM payment_receipts WHERE transaction_id = transactionId
   - Makbuz numarası
   - Merchant bilgileri
   - "Makbuzu Görüntüle" butonu → PDF viewer veya image
   - "Makbuzu Paylaş" butonu → Share sheet

4. ACTION BUTTONS:
   - Makbuzu İndir
   - Paylaş
   - Sorun Bildir (support form)
   - İptal Et (pending ise)
```

---

### ✅ PHASE 2: ÖDE BUTONU VE QR ÖDEME - 5-6 saat

#### 2.1. Ana Sayfa Tab Bar Güncelleme

**TALIMÂT:**
```
Tab Bar'ı 5 tab'e çıkar:
1. Ana Sayfa (house.fill)
2. Gruplar (person.2.fill)
3. ÖDE (qrcode.viewfinder) - MERKEZ, BÜYÜK, ÖZEL TASARIM
4. Aktivite (clock.fill)
5. Profil (person.circle.fill)

ÖDE TAB ÖZELLİKLERİ:
- Diğer tablardan 1.5x büyük
- Yuvarlak background (gradient: primary → secondary)
- Floating effect (shadow + elevation)
- Tap animation (scale + haptic feedback)
- Badge: Bekleyen grup payları sayısı