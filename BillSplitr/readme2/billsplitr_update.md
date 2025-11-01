# BillSplitr - Update & New Features Specification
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
3. ÖDE (creditcard.circle.fill) - MERKEZ, BÜY