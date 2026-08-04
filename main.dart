// ============================================================
//  Haiku / HakPay — Görev Tamamla, Kazan
//  Tek dosyalık Flutter uygulaması (main.dart olarak kullan)
// ============================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

// ─────────────────────────────────────────────────────────────
//  MAIN
// ─────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr', null);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D0618),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const HaikuApp());
}

class HaikuApp extends StatelessWidget {
  const HaikuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: MaterialApp(
        title: 'Haiku - Görev Tamamla, Kazan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const AuthGate(),
      ),
    );
  }
}

/// Giriş yapılmadıysa LoginScreen, yapıldıysa MainShell.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    if (provider.isAuthenticated) {
      return const MainShell();
    }
    return const LoginScreen();
  }
}

// ─────────────────────────────────────────────────────────────
//  PUAN / TL SABİTLERİ & GELİR MODELLERİ
// ─────────────────────────────────────────────────────────────

/// 1000 Puan = 1 TL
const int kPointsPerTl = 1000;

/// Üçlü ödüllü reklam setinden biri tamamlanınca
const int kTripleRewardedPoints = 200;

/// Ödüllü geçişli reklam (rewarded interstitial)
const int kRewardedInterstitialPoints = 50;

/// Normal interstitial aralığı
const Duration kInterstitialInterval = Duration(minutes: 5);

String formatPoints(num points) {
  final p = points.round();
  if (p >= 1000) {
    return '${NumberFormat('#,###', 'tr').format(p)} Puan';
  }
  return '$p Puan';
}

String formatTl(num points) => '₺${(points / kPointsPerTl).toStringAsFixed(2)}';

String formatPointsAndTl(num points) =>
    '${formatPoints(points)} · ${formatTl(points)}';

/// Gelir kaynağı türü (simülasyon)
enum RevenueSource { survey, gameOfferwall, banner, interstitial, rewardedAd }

/// Dağılım oranları: şirket / kullanıcı / gider
class RevenueSplit {
  final double company;
  final double user;
  final double expense;

  const RevenueSplit({
    required this.company,
    required this.user,
    required this.expense,
  });

  static RevenueSplit forSource(RevenueSource source) {
    switch (source) {
      case RevenueSource.survey:
        return const RevenueSplit(company: 0.60, user: 0.20, expense: 0.20);
      case RevenueSource.gameOfferwall:
        return const RevenueSplit(company: 0.50, user: 0.40, expense: 0.10);
      case RevenueSource.banner:
        return const RevenueSplit(company: 0.80, user: 0.0, expense: 0.20);
      case RevenueSource.interstitial:
        // Normal geçişli: %100 şirket
        return const RevenueSplit(company: 1.0, user: 0.0, expense: 0.0);
      case RevenueSource.rewardedAd:
        // Ödüllü reklam brütü: kullanıcıya puan, kalan şirket/gider simülasyonu
        return const RevenueSplit(company: 0.70, user: 0.20, expense: 0.10);
    }
  }
}

class RevenueLedgerEntry {
  final String id;
  final RevenueSource source;
  final double grossTl;
  final double companyTl;
  final double userTl;
  final double expenseTl;
  final DateTime date;
  final String note;

  const RevenueLedgerEntry({
    required this.id,
    required this.source,
    required this.grossTl,
    required this.companyTl,
    required this.userTl,
    required this.expenseTl,
    required this.date,
    required this.note,
  });
}

// ─────────────────────────────────────────────────────────────
//  THEME
// ─────────────────────────────────────────────────────────────

class AppColors {
  static const Color primaryPurple = Color(0xFF7B5CFA);
  static const Color primaryDark = Color(0xFF1A0B2E);
  static const Color background = Color(0xFF0D0618);
  static const Color glassFill = Color(0x22FFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color accentGold = Color(0xFFFFD700);
  static const Color accentGreen = Color(0xFF4ADE80);
  static const Color accentTeal = Color(0xFF2DD4BF);
  static const Color accentRed = Color(0xFFFF4B6E);
  static const Color textSecondary = Color(0xFFA0A0B8);

  static const LinearGradient purpleCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6B4EFF), Color(0xFF9B7BFA), Color(0xFF5B3FCC)],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A0B2E), Color(0xFF0D0618)],
  );
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primaryPurple,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryPurple,
        secondary: AppColors.accentGold,
        surface: Color(0xFF1A0B2E),
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryPurple,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      useMaterial3: true,
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  MODELS
// ─────────────────────────────────────────────────────────────

enum TaskType { survey, video, invite, rateApp, share, special }

class TaskModel {
  final String id;
  final String title;
  final String subtitle;
  final double reward;
  final TaskType type;
  final int? estimatedMinutes;

  const TaskModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.reward,
    required this.type,
    this.estimatedMinutes,
  });
}

const List<TaskModel> mockTasks = [
  TaskModel(
    id: 'survey_1',
    title: 'Anket Tamamla',
    subtitle: '5-7 dakika · Kısa anketleri tamamla, ödülünü kazan.',
    reward: 500, // 500 Puan = ₺0.50
    type: TaskType.survey,
    estimatedMinutes: 6,
  ),
  TaskModel(
    id: 'video_1',
    title: 'Video İzle',
    subtitle: '30 saniye · Kısa videoları izle, kazanmaya devam et.',
    reward: 300,
    type: TaskType.video,
    estimatedMinutes: 1,
  ),
  TaskModel(
    id: 'invite_1',
    title: 'Arkadaşını Davet Et',
    subtitle: 'Bonus Kazan · Arkadaşlarını davet et, bonus kazan!',
    reward: 1000,
    type: TaskType.invite,
  ),
  TaskModel(
    id: 'rate_1',
    title: 'Uygulama Puanla',
    subtitle: '2 dakika · Uygulamayı puanla, ödül kazan.',
    reward: 200,
    type: TaskType.rateApp,
    estimatedMinutes: 2,
  ),
  TaskModel(
    id: 'share_1',
    title: 'Paylaş & Kazan',
    subtitle: '1 dakika · Uygulamayı paylaş, ödül kazan.',
    reward: 400,
    type: TaskType.share,
    estimatedMinutes: 1,
  ),
  TaskModel(
    id: 'special_1',
    title: 'Özel Görevler',
    subtitle: 'Özel görevleri tamamla, yüksek ödüller kazan!',
    reward: 2000,
    type: TaskType.special,
  ),
];

/// VIP seviyeleri (tek seferlik / süreli paketler)
enum VipTier {
  none,
  bronze, // 30 TL — %1 ekstra, özel görevler
  gold, // 50 TL — %3 ekstra, 7 gün seri koruma
  diamond, // 250 TL — %10 ekstra, 14 gün reklamsız, erken erişim
}

extension VipTierX on VipTier {
  String get label {
    switch (this) {
      case VipTier.none:
        return 'Standart';
      case VipTier.bronze:
        return 'Bronz VIP';
      case VipTier.gold:
        return 'Altın VIP';
      case VipTier.diamond:
        return 'Elmas VIP';
    }
  }

  String get emoji {
    switch (this) {
      case VipTier.none:
        return '☆';
      case VipTier.bronze:
        return '🥉';
      case VipTier.gold:
        return '🥇';
      case VipTier.diamond:
        return '💎';
    }
  }

  /// Görev ekstra kazanç oranı
  double get taskBonusRate {
    switch (this) {
      case VipTier.none:
        return 0;
      case VipTier.bronze:
        return 0.01;
      case VipTier.gold:
        return 0.03;
      case VipTier.diamond:
        return 0.10;
    }
  }

  /// Paket fiyatı (TL)
  double get priceTl {
    switch (this) {
      case VipTier.none:
        return 0;
      case VipTier.bronze:
        return 30;
      case VipTier.gold:
        return 50;
      case VipTier.diamond:
        return 250;
    }
  }

  /// Günlük çark hakkı
  int get dailyWheelSpins {
    switch (this) {
      case VipTier.none:
        return 1;
      case VipTier.bronze:
        return 2;
      case VipTier.gold:
        return 3;
      case VipTier.diamond:
        return 5;
    }
  }

  bool get hasStreakProtection =>
      this == VipTier.gold || this == VipTier.diamond;

  bool get hasAdFree => this == VipTier.diamond;

  bool get hasEarlyAccess => this == VipTier.diamond || this == VipTier.gold;

  bool get hasVipTasks => this != VipTier.none;

  Color get badgeColor {
    switch (this) {
      case VipTier.none:
        return AppColors.textSecondary;
      case VipTier.bronze:
        return const Color(0xFFCD7F32);
      case VipTier.gold:
        return AppColors.accentGold;
      case VipTier.diamond:
        return const Color(0xFF7DD3FC);
    }
  }

  List<String> get perks {
    switch (this) {
      case VipTier.none:
        return ['Standart görevler', 'Günde 1 çark hakkı'];
      case VipTier.bronze:
        return [
          'Görevlerden %1 ekstra kazanç',
          'VIP özel görevlerine erişim',
          'Bronz rozet',
          'Günde 2 çark hakkı',
        ];
      case VipTier.gold:
        return [
          'Görevlerden %3 ekstra kazanç',
          '7 günlük seri koruma',
          'Altın rozet + ekstra görevler',
          'Günde 3 çark hakkı',
          'Erken erişim (sınırlı)',
        ];
      case VipTier.diamond:
        return [
          'Görevlerden %10 ekstra kazanç',
          '14 gün reklamsız kullanım',
          'Öncelikli anket / yüksek ödül',
          'Seri koruması + erken erişim',
          'Elmas rozet · Günde 5 çark',
        ];
    }
  }
}

/// Aylık abonelik: 30 TL/ay
const double kMonthlySubPriceTl = 30;
const int kSubExtraWheelSpins = 2;

class UserModel {
  final String id;
  final String displayName;
  final String email;
  final double balance;
  final double totalEarnings;
  final int completedTasks;
  final int invitedCount;
  final bool isPremium;
  final String? photoUrl;
  final VipTier vipTier;
  final DateTime? vipExpiresAt;
  final bool hasMonthlySubscription;
  final DateTime? subscriptionExpiresAt;
  final bool earlyAccessUnlocked;
  final int wheelSpinsToday;
  final DateTime? wheelSpinsResetDate;

  const UserModel({
    required this.id,
    required this.displayName,
    required this.email,
    this.balance = 0,
    this.totalEarnings = 0,
    this.completedTasks = 0,
    this.invitedCount = 0,
    this.isPremium = false,
    this.photoUrl,
    this.vipTier = VipTier.none,
    this.vipExpiresAt,
    this.hasMonthlySubscription = false,
    this.subscriptionExpiresAt,
    this.earlyAccessUnlocked = false,
    this.wheelSpinsToday = 0,
    this.wheelSpinsResetDate,
  });

  bool get isVipActive {
    if (vipTier == VipTier.none) return false;
    if (vipExpiresAt == null) return true; // ömür boyu
    return vipExpiresAt!.isAfter(DateTime.now());
  }

  bool get isSubActive {
    if (!hasMonthlySubscription) return false;
    if (subscriptionExpiresAt == null) return false;
    return subscriptionExpiresAt!.isAfter(DateTime.now());
  }

  VipTier get effectiveVip => isVipActive ? vipTier : VipTier.none;

  UserModel copyWith({
    String? id,
    String? displayName,
    String? email,
    double? balance,
    double? totalEarnings,
    int? completedTasks,
    int? invitedCount,
    bool? isPremium,
    String? photoUrl,
    VipTier? vipTier,
    DateTime? vipExpiresAt,
    bool clearVipExpiry = false,
    bool? hasMonthlySubscription,
    DateTime? subscriptionExpiresAt,
    bool? earlyAccessUnlocked,
    int? wheelSpinsToday,
    DateTime? wheelSpinsResetDate,
  }) {
    return UserModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      completedTasks: completedTasks ?? this.completedTasks,
      invitedCount: invitedCount ?? this.invitedCount,
      isPremium: isPremium ?? this.isPremium,
      photoUrl: photoUrl ?? this.photoUrl,
      vipTier: vipTier ?? this.vipTier,
      vipExpiresAt: clearVipExpiry ? null : (vipExpiresAt ?? this.vipExpiresAt),
      hasMonthlySubscription:
          hasMonthlySubscription ?? this.hasMonthlySubscription,
      subscriptionExpiresAt:
          subscriptionExpiresAt ?? this.subscriptionExpiresAt,
      earlyAccessUnlocked: earlyAccessUnlocked ?? this.earlyAccessUnlocked,
      wheelSpinsToday: wheelSpinsToday ?? this.wheelSpinsToday,
      wheelSpinsResetDate: wheelSpinsResetDate ?? this.wheelSpinsResetDate,
    );
  }
}

enum TransactionType {
  taskReward,
  withdrawal,
  referralBonus,
  transfer,
  dailyBonus,
  deposit,
  vipPurchase,
  subscription,
  wheelReward,
  shopPurchase,
}

/// Mağaza ürün kategorisi
enum ShopCategory { uc, vp, epin, papara, iban }

/// Satın alma öncesi zorunlu reklam tipi
enum AdRequirement { none, tripleRewarded, interstitial }

class ShopProduct {
  final String id;
  final String title;
  final String subtitle;
  final ShopCategory category;
  final double pricePoints;
  final IconData icon;
  final Color accent;
  final String codePrefix;
  final AdRequirement adRequirement;

  const ShopProduct({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.pricePoints,
    required this.icon,
    required this.accent,
    required this.codePrefix,
    this.adRequirement = AdRequirement.none,
  });
}

class InventoryItem {
  final String id;
  final String productId;
  final String title;
  final String code;
  final DateTime purchasedAt;
  final double paidPoints;

  const InventoryItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.code,
    required this.purchasedAt,
    required this.paidPoints,
  });
}

const List<ShopProduct> mockShopProducts = [
  // IBAN çekimleri
  ShopProduct(
    id: 'iban_50',
    title: '50 TL IBAN',
    subtitle: 'Banka hesabına çekim · 3’lü reklam zorunlu',
    category: ShopCategory.iban,
    pricePoints: 55000,
    icon: Icons.account_balance,
    accent: Color(0xFF9B7BFA),
    codePrefix: 'IBAN50',
    adRequirement: AdRequirement.tripleRewarded,
  ),
  ShopProduct(
    id: 'iban_100',
    title: '100 TL IBAN',
    subtitle: 'Banka hesabına çekim · Geçişli reklam',
    category: ShopCategory.iban,
    pricePoints: 100000,
    icon: Icons.account_balance,
    accent: Color(0xFF9B7BFA),
    codePrefix: 'IBAN100',
    adRequirement: AdRequirement.interstitial,
  ),
  ShopProduct(
    id: 'iban_250',
    title: '250 TL IBAN',
    subtitle: 'Banka hesabına çekim · Geçişli reklam',
    category: ShopCategory.iban,
    pricePoints: 245000,
    icon: Icons.account_balance,
    accent: Color(0xFF9B7BFA),
    codePrefix: 'IBAN250',
    adRequirement: AdRequirement.interstitial,
  ),
  ShopProduct(
    id: 'iban_1000',
    title: '1.000 TL IBAN',
    subtitle: 'Banka hesabına çekim · Geçişli reklam',
    category: ShopCategory.iban,
    pricePoints: 975000,
    icon: Icons.account_balance,
    accent: Color(0xFFFFD700),
    codePrefix: 'IBAN1K',
    adRequirement: AdRequirement.interstitial,
  ),
  // UC
  ShopProduct(
    id: 'uc_30',
    title: '30 UC',
    subtitle: 'PUBG Mobile · 3’lü reklam zorunlu',
    category: ShopCategory.uc,
    pricePoints: 30000,
    icon: Icons.sports_esports,
    accent: Color(0xFFFFA24B),
    codePrefix: 'UC30',
    adRequirement: AdRequirement.tripleRewarded,
  ),
  ShopProduct(
    id: 'uc_60',
    title: '60 UC',
    subtitle: 'PUBG Mobile · Geçişli reklam',
    category: ShopCategory.uc,
    pricePoints: 47000,
    icon: Icons.sports_esports,
    accent: Color(0xFFFFA24B),
    codePrefix: 'UC60',
    adRequirement: AdRequirement.interstitial,
  ),
  // Play Store
  ShopProduct(
    id: 'gp_25',
    title: '25 TL Play Store',
    subtitle: 'Google Play kodu · 3’lü reklam zorunlu',
    category: ShopCategory.epin,
    pricePoints: 30000,
    icon: Icons.shop,
    accent: Color(0xFF4ADE80),
    codePrefix: 'GP25',
    adRequirement: AdRequirement.tripleRewarded,
  ),
  ShopProduct(
    id: 'gp_100',
    title: '100 TL Play Store',
    subtitle: 'Google Play kodu · Geçişli reklam',
    category: ShopCategory.epin,
    pricePoints: 100000,
    icon: Icons.shop,
    accent: Color(0xFF4ADE80),
    codePrefix: 'GP100',
    adRequirement: AdRequirement.interstitial,
  ),
];

/// Etkinlik modeli
class EventModel {
  final String id;
  final String title;
  final String description;
  final double rewardPoints;
  final String badge;
  final bool requiresAd;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardPoints,
    required this.badge,
    this.requiresAd = false,
  });
}

const List<EventModel> mockEvents = [
  EventModel(
    id: 'evt_daily',
    title: 'Günlük Giriş Bonusu',
    description: 'Her gün uygulamaya gir, 100 puan kazan.',
    rewardPoints: 100,
    badge: '📅',
  ),
  EventModel(
    id: 'evt_ad_burst',
    title: 'Reklam Maratonu',
    description: '3’lü ödüllü seti tamamla, ekstra 300 puan al.',
    rewardPoints: 300,
    badge: '📺',
    requiresAd: true,
  ),
  EventModel(
    id: 'evt_weekend',
    title: 'Hafta Sonu Fırtınası',
    description: 'Hafta sonu özel: tek seferlik 500 puan.',
    rewardPoints: 500,
    badge: '⚡',
  ),
  EventModel(
    id: 'evt_invite',
    title: 'Davet Yarışı',
    description: 'Arkadaş davet et simülasyonu · 750 puan.',
    rewardPoints: 750,
    badge: '🤝',
  ),
];

/// Erken erişim ek ücreti (puan)
const int kEarlyAccessExtraPoints = 5000;

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final bool isCredit;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.isCredit,
  });
}

enum GameGenre { rpg, puzzle, strategy, action, casual }

class GameOfferModel {
  final String id;
  final String name;
  final String genreLabel;
  final GameGenre genre;
  final double reward;
  final String requirement;
  final String timeLeft;
  final IconData icon;
  final Color accent;

  const GameOfferModel({
    required this.id,
    required this.name,
    required this.genreLabel,
    required this.genre,
    required this.reward,
    required this.requirement,
    required this.timeLeft,
    required this.icon,
    required this.accent,
  });
}

const List<GameOfferModel> mockGameOffers = [
  GameOfferModel(
    id: 'game_rpg_1',
    name: 'Shadow Legends RPG',
    genreLabel: 'RPG',
    genre: GameGenre.rpg,
    reward: 3500,
    requirement: 'Seviye 10\'a ulaş',
    timeLeft: '7 gün kaldı',
    icon: Icons.sports_esports,
    accent: Color(0xFF9B7BFA),
  ),
  GameOfferModel(
    id: 'game_puzzle_1',
    name: 'Crystal Match 3',
    genreLabel: 'Bulmaca',
    genre: GameGenre.puzzle,
    reward: 1800,
    requirement: '50 seviye tamamla',
    timeLeft: '5 gün kaldı',
    icon: Icons.extension,
    accent: Color(0xFF2DD4BF),
  ),
  GameOfferModel(
    id: 'game_strategy_1',
    name: 'Empire War Strategy',
    genreLabel: 'Strateji',
    genre: GameGenre.strategy,
    reward: 4000,
    requirement: 'Şehir merkezi Lv.8',
    timeLeft: '14 gün kaldı',
    icon: Icons.account_balance,
    accent: Color(0xFFFFA24B),
  ),
  GameOfferModel(
    id: 'game_action_1',
    name: 'Neon Racer Turbo',
    genreLabel: 'Aksiyon',
    genre: GameGenre.action,
    reward: 2500,
    requirement: '10 yarış kazan',
    timeLeft: '3 gün kaldı',
    icon: Icons.speed,
    accent: Color(0xFF4B9BFF),
  ),
  GameOfferModel(
    id: 'game_casual_1',
    name: 'Farm Valley Idle',
    genreLabel: 'Casual',
    genre: GameGenre.casual,
    reward: 2200,
    requirement: 'Çiftliği 5. güne getir',
    timeLeft: '10 gün kaldı',
    icon: Icons.eco,
    accent: Color(0xFFFFD700),
  ),
];

// ─────────────────────────────────────────────────────────────
//  PROVIDER
// ─────────────────────────────────────────────────────────────

class UserProvider extends ChangeNotifier {
  UserModel? _user;
  List<TransactionModel> _transactions = [];
  List<RevenueLedgerEntry> _revenueLedger = [];
  List<InventoryItem> _inventory = [];
  bool _loading = true;
  bool _isAuthenticated = false;

  /// Üçlü ödüllü reklam setinde tamamlanan slot (0..3)
  int _tripleRewardedCompleted = 0;

  /// Son normal interstitial zamanı
  DateTime? _lastInterstitialAt;

  double _companyRevenueTl = 0;
  double _expensePoolTl = 0;

  UserModel? get user => _user;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<RevenueLedgerEntry> get revenueLedger =>
      List.unmodifiable(_revenueLedger);
  List<InventoryItem> get inventory => List.unmodifiable(_inventory);
  bool get loading => _loading;
  bool get isAuthenticated => _isAuthenticated;
  int get tripleRewardedCompleted => _tripleRewardedCompleted;
  int get tripleRewardedRemaining =>
      (3 - _tripleRewardedCompleted).clamp(0, 3);
  double get companyRevenueTl => _companyRevenueTl;
  double get expensePoolTl => _expensePoolTl;

  /// Bakiye puan (UserModel.balance = puan)
  double get balancePoints => _user?.balance ?? 0;
  double get balanceTl => balancePoints / kPointsPerTl;

  UserProvider() {
    _loading = false;
  }

  Future<void> login({String? displayName, String? email}) async {
    _loading = true;
    notifyListeners();
    // Zorunlu giriş interstitial simülasyonu (şirkete %100)
    await simulateNormalInterstitial(reason: 'Giriş reklamı');
    await Future.delayed(const Duration(milliseconds: 400));
    await _initDemoUser(
      displayName: displayName ?? 'Kullanıcı Adı',
      email: email ?? 'kullanici@haiku.app',
    );
    _isAuthenticated = true;
    _loading = false;
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    _user = null;
    _transactions = [];
    _revenueLedger = [];
    _inventory = [];
    _claimedEventIds.clear();
    _tripleRewardedCompleted = 0;
    _lastInterstitialAt = null;
    _companyRevenueTl = 0;
    _expensePoolTl = 0;
    notifyListeners();
  }

  /// Reklam doğrulama: triple veya interstitial tamamlanmadan false
  Future<bool> completeAdRequirement(AdRequirement req) async {
    if (req == AdRequirement.none) return true;
    if (req == AdRequirement.interstitial) {
      await simulateNormalInterstitial(reason: 'Satın alma doğrulama reklamı');
      return true;
    }
    if (req == AdRequirement.tripleRewarded) {
      // 3 slot sırayla; set doluysa önce sıfırla
      if (_tripleRewardedCompleted >= 3) {
        resetTripleRewardedSet();
      }
      for (var i = 0; i < 3; i++) {
        final ok = await watchTripleRewardedSlot();
        if (!ok) return false;
      }
      resetTripleRewardedSet();
      return true;
    }
    return true;
  }

  /// Mağazadan ürün / IBAN çekim — önce reklam, sonra bakiye
  Future<String?> purchaseShopProduct(
    ShopProduct product, {
    bool adsAlreadyVerified = false,
  }) async {
    if (_user == null) return 'Oturum yok';
    if (_user!.balance < product.pricePoints) {
      return 'Yetersiz bakiye · ${formatPointsAndTl(product.pricePoints)} gerekli';
    }
    if (!adsAlreadyVerified && product.adRequirement != AdRequirement.none) {
      final adsOk = await completeAdRequirement(product.adRequirement);
      if (!adsOk) return 'Reklam doğrulaması tamamlanmadı';
    }
    await Future.delayed(const Duration(milliseconds: 500));
    final code =
        '${product.codePrefix}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    _user = _user!.copyWith(balance: _user!.balance - product.pricePoints);
    final item = InventoryItem(
      id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
      productId: product.id,
      title: '${product.title} · ${product.subtitle}',
      code: code,
      purchasedAt: DateTime.now(),
      paidPoints: product.pricePoints,
    );
    _inventory = [item, ..._inventory];
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Mağaza: ${product.title}',
        amount: product.pricePoints,
        date: DateTime.now(),
        type: TransactionType.shopPurchase,
        isCredit: false,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return null;
  }

  VipTier get vipTier => _user?.effectiveVip ?? VipTier.none;
  bool get hasMonthlySub => _user?.isSubActive ?? false;
  bool get hasEarlyAccess =>
      (_user?.earlyAccessUnlocked ?? false) || vipTier.hasEarlyAccess;
  bool get isAdFree => vipTier.hasAdFree;

  /// Kalan günlük çark hakkı (VIP + abone ekstra)
  int get wheelSpinsRemaining {
    if (_user == null) return 0;
    _ensureWheelDay();
    final base = vipTier.dailyWheelSpins;
    final subBonus = hasMonthlySub ? kSubExtraWheelSpins : 0;
    final used = _user!.wheelSpinsToday;
    return (base + subBonus - used).clamp(0, 99);
  }

  void _ensureWheelDay() {
    if (_user == null) return;
    final today = DateTime.now();
    final reset = _user!.wheelSpinsResetDate;
    if (reset == null ||
        reset.year != today.year ||
        reset.month != today.month ||
        reset.day != today.day) {
      _user = _user!.copyWith(
        wheelSpinsToday: 0,
        wheelSpinsResetDate: today,
      );
    }
  }

  Future<void> _initDemoUser({
    String displayName = 'Kullanıcı Adı',
    String email = 'kullanici@haiku.app',
  }) async {
    // 125.60 TL = 125600 Puan
    _user = UserModel(
      id: 'demo_user_1',
      displayName: displayName,
      email: email,
      balance: 125600,
      totalEarnings: 125600,
      completedTasks: 12,
      invitedCount: 5,
      isPremium: true,
      vipTier: VipTier.none,
      hasMonthlySubscription: false,
      earlyAccessUnlocked: false,
      wheelSpinsToday: 0,
      wheelSpinsResetDate: DateTime.now(),
    );

    _transactions = [
      TransactionModel(
        id: 'tx1',
        title: 'Anket Tamamlandı',
        amount: 500,
        date: DateTime(2025, 5, 8, 14, 32),
        type: TransactionType.taskReward,
        isCredit: true,
      ),
      TransactionModel(
        id: 'tx2',
        title: 'Video İzleme',
        amount: 300,
        date: DateTime(2025, 5, 8, 13, 47),
        type: TransactionType.taskReward,
        isCredit: true,
      ),
      TransactionModel(
        id: 'tx3',
        title: 'Arkadaş Daveti',
        amount: 1000,
        date: DateTime(2025, 5, 7, 18, 21),
        type: TransactionType.referralBonus,
        isCredit: true,
      ),
      TransactionModel(
        id: 'tx4',
        title: 'Para Çekme',
        amount: 25000,
        date: DateTime(2025, 5, 8, 13, 47),
        type: TransactionType.withdrawal,
        isCredit: false,
      ),
      TransactionModel(
        id: 'tx5',
        title: 'Referans Bonusu',
        amount: 10000,
        date: DateTime(2025, 5, 8, 11, 15),
        type: TransactionType.referralBonus,
        isCredit: true,
      ),
      TransactionModel(
        id: 'tx6',
        title: 'Günlük Bonus',
        amount: 800,
        date: DateTime(2025, 5, 7, 9, 0),
        type: TransactionType.dailyBonus,
        isCredit: true,
      ),
    ];
  }

  void _recordRevenue({
    required RevenueSource source,
    required double grossTl,
    required String note,
  }) {
    final split = RevenueSplit.forSource(source);
    final company = grossTl * split.company;
    final userShare = grossTl * split.user;
    final expense = grossTl * split.expense;
    _companyRevenueTl += company;
    _expensePoolTl += expense;
    _revenueLedger = [
      RevenueLedgerEntry(
        id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
        source: source,
        grossTl: grossTl,
        companyTl: company,
        userTl: userShare,
        expenseTl: expense,
        date: DateTime.now(),
        note: note,
      ),
      ..._revenueLedger,
    ];
  }

  void _creditUserPoints(double points, String title, TransactionType type) {
    if (_user == null || points <= 0) return;
    _user = _user!.copyWith(
      balance: _user!.balance + points,
      totalEarnings: _user!.totalEarnings + points,
    );
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        amount: points,
        date: DateTime.now(),
        type: type,
        isCredit: true,
      ),
      ..._transactions,
    ];
  }

  /// Görev / anket / oyun — reward PUAN + VIP ekstra oran
  Future<void> simulateExternalTask({
    required String title,
    required double reward,
    TaskType? taskType,
    bool isGame = false,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    if (_user == null) return;

    final bonusRate = vipTier.taskBonusRate;
    final bonus = (reward * bonusRate).roundToDouble();
    final totalReward = reward + bonus;

    _user = _user!.copyWith(
      balance: _user!.balance + totalReward,
      totalEarnings: _user!.totalEarnings + totalReward,
      completedTasks: _user!.completedTasks + 1,
    );

    final titleWithBonus = bonus > 0
        ? '$title (+VIP ${formatPoints(bonus)})'
        : title;

    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: titleWithBonus,
        amount: totalReward,
        date: DateTime.now(),
        type: TransactionType.taskReward,
        isCredit: true,
      ),
      ..._transactions,
    ];

    final userTl = totalReward / kPointsPerTl;
    if (isGame) {
      final gross = userTl / 0.40;
      _recordRevenue(
        source: RevenueSource.gameOfferwall,
        grossTl: gross,
        note: 'Oyun offerwall: $title',
      );
    } else if (taskType == TaskType.survey) {
      final gross = userTl / 0.20;
      _recordRevenue(
        source: RevenueSource.survey,
        grossTl: gross,
        note: 'Anket: $title',
      );
    }

    notifyListeners();
  }

  /// VIP paket satın alma (bakiye TL karşılığından düşer) — simülasyon
  Future<String?> purchaseVip(VipTier tier, {bool lifetime = true}) async {
    if (_user == null) return 'Oturum yok';
    if (tier == VipTier.none) return 'Geçersiz paket';
    final costPoints = tier.priceTl * kPointsPerTl;
    if (_user!.balance < costPoints) return 'Yetersiz bakiye';

    await Future.delayed(const Duration(milliseconds: 700));
    final expires = lifetime
        ? null
        : DateTime.now().add(const Duration(days: 30));

    _user = _user!.copyWith(
      balance: _user!.balance - costPoints,
      vipTier: tier,
      vipExpiresAt: expires,
      clearVipExpiry: lifetime,
      isPremium: true,
      earlyAccessUnlocked:
          tier.hasEarlyAccess ? true : _user!.earlyAccessUnlocked,
    );
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: '${tier.emoji} ${tier.label} satın alındı',
        amount: costPoints,
        date: DateTime.now(),
        type: TransactionType.vipPurchase,
        isCredit: false,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return null;
  }

  /// Aylık abonelik 30 TL
  Future<String?> purchaseMonthlySubscription() async {
    if (_user == null) return 'Oturum yok';
    final costPoints = kMonthlySubPriceTl * kPointsPerTl;
    if (_user!.balance < costPoints) return 'Yetersiz bakiye';

    await Future.delayed(const Duration(milliseconds: 700));
    _user = _user!.copyWith(
      balance: _user!.balance - costPoints,
      hasMonthlySubscription: true,
      subscriptionExpiresAt: DateTime.now().add(const Duration(days: 30)),
    );
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: '⭐ Aylık Abonelik (30 gün)',
        amount: costPoints,
        date: DateTime.now(),
        type: TransactionType.subscription,
        isCredit: false,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return null;
  }

  /// Erken erişim: +5000 puan + 3’lü reklam zorunlu
  Future<String?> unlockEarlyAccess() async {
    if (_user == null) return 'Oturum yok';
    if (_user!.earlyAccessUnlocked || vipTier.hasEarlyAccess) {
      return 'Erken erişim zaten açık';
    }
    if (_user!.balance < kEarlyAccessExtraPoints) {
      return 'Yetersiz bakiye · ${formatPoints(kEarlyAccessExtraPoints)} gerekli';
    }
    final adsOk =
        await completeAdRequirement(AdRequirement.tripleRewarded);
    if (!adsOk) return 'Reklam doğrulaması tamamlanmadı';

    _user = _user!.copyWith(
      balance: _user!.balance - kEarlyAccessExtraPoints,
      earlyAccessUnlocked: true,
    );
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Erken Erişim (+${kEarlyAccessExtraPoints} puan)',
        amount: kEarlyAccessExtraPoints.toDouble(),
        date: DateTime.now(),
        type: TransactionType.shopPurchase,
        isCredit: false,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return null;
  }

  final Set<String> _claimedEventIds = {};

  bool isEventClaimed(String id) => _claimedEventIds.contains(id);

  /// Etkinlik ödülü talep et
  Future<String?> claimEvent(EventModel event) async {
    if (_user == null) return 'Oturum yok';
    if (_claimedEventIds.contains(event.id)) return 'Bu etkinlik zaten alındı';
    if (event.requiresAd) {
      final ok = await completeAdRequirement(AdRequirement.tripleRewarded);
      if (!ok) return 'Reklam doğrulaması tamamlanmadı';
    }
    _claimedEventIds.add(event.id);
    _creditUserPoints(
      event.rewardPoints,
      '${event.badge} ${event.title}',
      TransactionType.dailyBonus,
    );
    notifyListeners();
    return null;
  }

  /// Çark çevir — günlük haktan düşer, rastgele puan ödülü
  Future<int?> spinWheel() async {
    if (_user == null) return null;
    _ensureWheelDay();
    if (wheelSpinsRemaining <= 0) return null;

    await Future.delayed(const Duration(milliseconds: 900));
    final prizes = vipTier == VipTier.diamond
        ? [50, 100, 200, 500, 1000, 50]
        : vipTier == VipTier.gold
            ? [30, 50, 100, 200, 300, 50]
            : vipTier == VipTier.bronze
                ? [20, 40, 80, 150, 20, 40]
                : [10, 20, 30, 50, 100, 10];
    final prize = prizes[DateTime.now().millisecond % prizes.length];

    _user = _user!.copyWith(wheelSpinsToday: _user!.wheelSpinsToday + 1);
    _creditUserPoints(
      prize.toDouble(),
      '🎡 Çark ödülü',
      TransactionType.wheelReward,
    );
    notifyListeners();
    return prize;
  }

  /// Reklam izleyerek +1 çark hakkı (günlük kullanımdan düşmez; ek hak)
  Future<void> earnExtraWheelSpinFromAd() async {
    await Future.delayed(const Duration(milliseconds: 1100));
    if (_user == null) return;
    _ensureWheelDay();
    // wheelSpinsToday azaltarak "ekstra hak" simüle: used -1 (min 0)
    final used = (_user!.wheelSpinsToday - 1).clamp(0, 99);
    _user = _user!.copyWith(wheelSpinsToday: used);
    await simulateNormalInterstitial(reason: 'Çark ekstra hak reklamı');
    // interstitial user'a puan vermez; ekstra spin sağlanır
    notifyListeners();
  }

  /// Üçlü ödüllü reklam setinden bir slot (200 Puan)
  Future<bool> watchTripleRewardedSlot() async {
    if (_tripleRewardedCompleted >= 3) return false;
    await Future.delayed(const Duration(milliseconds: 1500));
    _tripleRewardedCompleted++;
    _creditUserPoints(
      kTripleRewardedPoints.toDouble(),
      'Ödüllü Reklam Seti (${_tripleRewardedCompleted}/3)',
      TransactionType.taskReward,
    );
    _recordRevenue(
      source: RevenueSource.rewardedAd,
      grossTl: (kTripleRewardedPoints / kPointsPerTl) / 0.20,
      note: 'Üçlü set slot ${_tripleRewardedCompleted}',
    );
    notifyListeners();
    return true;
  }

  void resetTripleRewardedSet() {
    _tripleRewardedCompleted = 0;
    notifyListeners();
  }

  /// Ödüllü geçişli reklam → 50 Puan
  Future<void> watchRewardedInterstitial() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    _creditUserPoints(
      kRewardedInterstitialPoints.toDouble(),
      'Ödüllü Geçişli Reklam',
      TransactionType.taskReward,
    );
    _recordRevenue(
      source: RevenueSource.rewardedAd,
      grossTl: (kRewardedInterstitialPoints / kPointsPerTl) / 0.20,
      note: 'Rewarded interstitial',
    );
    notifyListeners();
  }

  /// Normal interstitial — kullanıcıya puan yok, %100 şirket
  /// Elmas VIP reklamsız: atlanır
  Future<void> simulateNormalInterstitial({String reason = 'Geçiş reklamı'}) async {
    if (isAdFree) {
      _lastInterstitialAt = DateTime.now();
      notifyListeners();
      return;
    }
    await Future.delayed(const Duration(milliseconds: 900));
    _lastInterstitialAt = DateTime.now();
    _recordRevenue(
      source: RevenueSource.interstitial,
      grossTl: 0.15,
      note: reason,
    );
    notifyListeners();
  }

  /// Banner tıklama / gösterim simülasyonu
  Future<void> simulateBannerImpression() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _recordRevenue(
      source: RevenueSource.banner,
      grossTl: 0.02,
      note: 'Banner gösterim',
    );
    notifyListeners();
  }

  bool get shouldShowPeriodicInterstitial {
    if (_lastInterstitialAt == null) return true;
    return DateTime.now().difference(_lastInterstitialAt!) >=
        kInterstitialInterval;
  }

  /// amountTl: çekilecek TL; puan = amountTl * 1000
  Future<String?> requestWithdrawal({
    required double amountTl,
    required String paymentInfo,
  }) async {
    if (_user == null) return 'Oturum bulunamadı';
    if (amountTl <= 0) return 'Geçersiz tutar';
    final points = amountTl * kPointsPerTl;
    if (points > _user!.balance) return 'Yetersiz bakiye';
    if (paymentInfo.trim().isEmpty) return 'Papara No veya IBAN gerekli';

    await Future.delayed(const Duration(milliseconds: 800));
    _user = _user!.copyWith(balance: _user!.balance - points);
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Para Çekme Talebi',
        amount: points,
        date: DateTime.now(),
        type: TransactionType.withdrawal,
        isCredit: false,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return null;
  }

  /// Demo bakiye: amountTl → puan
  Future<void> depositBalance(double amountTl) async {
    if (_user == null || amountTl <= 0) return;
    final points = amountTl * kPointsPerTl;
    await Future.delayed(const Duration(milliseconds: 600));
    _user = _user!.copyWith(balance: _user!.balance + points);
    _transactions = [
      TransactionModel(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Bakiye Yükleme (Demo)',
        amount: points,
        date: DateTime.now(),
        type: TransactionType.deposit,
        isCredit: true,
      ),
      ..._transactions,
    ];
    notifyListeners();
  }

  void updateProfile({String? displayName, String? email}) {
    if (_user == null) return;
    _user = _user!.copyWith(
      displayName: displayName ?? _user!.displayName,
      email: email ?? _user!.email,
    );
    notifyListeners();
  }

  Future<void> refresh() async {
    if (!_isAuthenticated) return;
    _loading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 400));
    await _initDemoUser(
      displayName: _user?.displayName ?? 'Kullanıcı Adı',
      email: _user?.email ?? 'kullanici@haiku.app',
    );
    _loading = false;
    notifyListeners();
  }
}

// ─────────────────────────────────────────────────────────────
//  LOGIN SCREEN
// ─────────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _busy = false;
  bool _showEmailForm = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _doLogin({String? name, String? email}) async {
    setState(() => _busy = true);
    await context.read<UserProvider>().login(
          displayName: name,
          email: email,
        );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return StarryBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.purpleCardGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryPurple.withOpacity(0.45),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.attach_money,
                      color: Colors.white, size: 44),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Haiku',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Görev tamamla, ödül kazan',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 40),
                if (!_showEmailForm) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => _doLogin(
                                name: 'Google Kullanıcı',
                                email: 'google@haiku.app',
                              ),
                      icon: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.g_mobiledata, size: 28),
                      label: Text(
                        _busy ? 'Giriş yapılıyor...' : 'Google ile Giriş Yap',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _showEmailForm = true),
                      icon: const Icon(Icons.email_outlined, size: 20),
                      label: const Text(
                        'E-posta ile Kayıt Ol',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => _doLogin(
                              name: 'Demo Kullanıcı',
                              email: 'demo@haiku.app',
                            ),
                    child: const Text(
                      'Demo olarak devam et →',
                      style: TextStyle(
                        color: AppColors.accentGold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: _nameCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: _authInputDecoration('Ad Soyad', Icons.person_outline),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: _authInputDecoration('E-posta', Icons.email_outlined),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _busy
                          ? null
                          : () {
                              final name = _nameCtrl.text.trim().isEmpty
                                  ? 'Yeni Üye'
                                  : _nameCtrl.text.trim();
                              final email = _emailCtrl.text.trim().isEmpty
                                  ? 'uye@haiku.app'
                                  : _emailCtrl.text.trim();
                              _doLogin(name: name, email: email);
                            },
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Kayıt Ol & Giriş Yap',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => setState(() => _showEmailForm = false),
                    child: const Text('← Geri',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
                const SizedBox(height: 32),
                const Text(
                  'Giriş yaparak kullanım koşullarını kabul edersiniz.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _authInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
      filled: true,
      fillColor: AppColors.glassFill,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.glassBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primaryPurple),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  DIALOGS (Çekim / Yükleme / Bildirim / Profil)
// ─────────────────────────────────────────────────────────────

Future<void> showWithdrawDialog(BuildContext context) async {
  final provider = context.read<UserProvider>();
  final amountCtrl = TextEditingController();
  final paymentCtrl = TextEditingController();
  var submitting = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A0B2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final bottom = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Para Çek',
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(
                  'Kullanılabilir: ${formatPointsAndTl(provider.user?.balance ?? 0)}',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  '1000 Puan = 1 TL',
                  style: TextStyle(
                      color: AppColors.accentGold, fontSize: 11),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: amountCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Çekilecek tutar (TL)',
                    labelStyle:
                        const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.payments,
                        color: AppColors.accentGold),
                    filled: true,
                    fillColor: AppColors.glassFill,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: paymentCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Papara No / IBAN',
                    labelStyle:
                        const TextStyle(color: AppColors.textSecondary),
                    prefixIcon: const Icon(Icons.account_balance_wallet_outlined,
                        color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.glassFill,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: AppColors.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            final amountTl =
                                double.tryParse(amountCtrl.text.trim()) ?? 0;
                            setModal(() => submitting = true);
                            final err = await provider.requestWithdrawal(
                              amountTl: amountTl,
                              paymentInfo: paymentCtrl.text,
                            );
                            setModal(() => submitting = false);
                            if (!ctx.mounted) return;
                            Navigator.pop(ctx);
                            if (err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err),
                                  backgroundColor: AppColors.accentRed,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Talebiniz alındı! ₺${amountTl.toStringAsFixed(2)} (${formatPoints(amountTl * kPointsPerTl)}) 24 saat içinde hesabınıza yatırılacaktır.',
                                  ),
                                  backgroundColor: AppColors.accentGreen,
                                  duration: const Duration(seconds: 4),
                                ),
                              );
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Çekim Talebi Gönder',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showDepositDialog(BuildContext context) async {
  final provider = context.read<UserProvider>();
  final amounts = [5.0, 10.0, 25.0, 50.0];

  await showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1A0B2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Para Yükle (Demo)',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text(
              'İnceleme için test bakiyesi ekleyin. Gerçek ödeme alınmaz.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: amounts
                  .map(
                    (a) => ActionChip(
                      label: Text('+\$${a.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      backgroundColor:
                          AppColors.primaryPurple.withOpacity(0.3),
                      side: const BorderSide(color: AppColors.glassBorder),
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await provider.depositBalance(a);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '+${formatPoints(a * kPointsPerTl)} (${formatTl(a * kPointsPerTl)}) eklendi!'),
                              backgroundColor: AppColors.accentGreen,
                            ),
                          );
                        }
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showNotificationsDialog(BuildContext context) async {
  await showModalBottomSheet(
    context: context,
    backgroundColor: const Color(0xFF1A0B2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final items = [
        ('Görev tamamlandı', 'Anket ödülünüz hesabınıza eklendi.', true),
        ('Haftalık bonus', '7 günlük seriniz için +\$0.80 bonus!', true),
        ('Çekim güncellemesi', 'Son çekim talebiniz işleme alındı.', false),
      ];
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Bildirimler',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...items.map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: (e.$3
                          ? AppColors.accentGreen
                          : AppColors.primaryPurple)
                      .withOpacity(0.2),
                  child: Icon(
                    e.$3 ? Icons.check_circle : Icons.notifications,
                    color: e.$3
                        ? AppColors.accentGreen
                        : AppColors.primaryPurple,
                    size: 20,
                  ),
                ),
                title: Text(e.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(e.$2,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<void> showEditProfileDialog(BuildContext context) async {
  final provider = context.read<UserProvider>();
  final nameCtrl =
      TextEditingController(text: provider.user?.displayName ?? '');
  final emailCtrl = TextEditingController(text: provider.user?.email ?? '');

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1A0B2E),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final bottom = MediaQuery.of(ctx).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Profili Düzenle',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Görünen ad',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.glassFill,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'E-posta',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.glassFill,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  provider.updateProfile(
                    displayName: nameCtrl.text.trim().isEmpty
                        ? null
                        : nameCtrl.text.trim(),
                    email: emailCtrl.text.trim().isEmpty
                        ? null
                        : emailCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Profil güncellendi'),
                      backgroundColor: AppColors.accentGreen,
                    ),
                  );
                },
                child: const Text('Kaydet',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
    },
  );
}

// ─────────────────────────────────────────────────────────────
//  WIDGETS
// ─────────────────────────────────────────────────────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Gradient? gradient;
  final double borderRadius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.gradient,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? AppColors.glassFill : null,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: AppColors.glassBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class StarryBackground extends StatelessWidget {
  final Widget child;
  const StarryBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.darkGradient),
      child: Stack(
        children: [
          ...List.generate(40, (i) {
            final rng = i * 37;
            final left = (rng % 100) / 100.0;
            final top = ((rng * 13) % 100) / 100.0;
            final s = 1.0 + (rng % 3);
            return Positioned(
              left: size.width * left,
              top: size.height * top,
              child: Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3 + (rng % 5) * 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
          child,
        ],
      ),
    );
  }
}

class HaikuAppBar extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;

  const HaikuAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.glassFill,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppColors.glassBorder),
                ),
              ),
            )
          else
            const SizedBox(width: 48),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () => showNotificationsDialog(context),
                icon: const Icon(Icons.notifications_none, size: 22),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.glassFill,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.glassBorder),
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accentRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

IconData iconForTaskType(TaskType type) {
  switch (type) {
    case TaskType.survey:
      return Icons.assignment_turned_in;
    case TaskType.video:
      return Icons.play_circle_fill;
    case TaskType.invite:
      return Icons.group_add;
    case TaskType.rateApp:
      return Icons.star;
    case TaskType.share:
      return Icons.share;
    case TaskType.special:
      return Icons.emoji_events;
  }
}

Color colorForTaskType(TaskType type) {
  switch (type) {
    case TaskType.survey:
      return const Color(0xFF9B7BFA);
    case TaskType.video:
      return AppColors.accentTeal;
    case TaskType.invite:
      return const Color(0xFFFFA24B);
    case TaskType.rateApp:
      return AppColors.accentGold;
    case TaskType.share:
      return const Color(0xFF4B9BFF);
    case TaskType.special:
      return const Color(0xFFFFA24B);
  }
}

class TaskTile extends StatelessWidget {
  final TaskModel task;
  final bool isLoading;
  final VoidCallback onStart;

  const TaskTile({
    super.key,
    required this.task,
    required this.onStart,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colorForTaskType(task.type).withOpacity(0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconForTaskType(task.type),
                color: colorForTaskType(task.type)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(task.subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.monetization_on,
                        color: AppColors.accentGold, size: 14),
                    const SizedBox(width: 4),
                    Text('+${formatPoints(task.reward)}',
                        style: const TextStyle(
                            color: AppColors.accentGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 84,
            child: ElevatedButton(
              onPressed: isLoading ? null : onStart,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Başla', style: TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionModel tx;
  const TransactionTile({super.key, required this.tx});

  IconData get _icon {
    switch (tx.type) {
      case TransactionType.taskReward:
        return Icons.assignment_turned_in;
      case TransactionType.withdrawal:
        return Icons.arrow_upward;
      case TransactionType.referralBonus:
        return Icons.group_add;
      case TransactionType.transfer:
        return Icons.swap_horiz;
      case TransactionType.dailyBonus:
        return Icons.card_giftcard;
      case TransactionType.deposit:
        return Icons.arrow_downward;
      case TransactionType.vipPurchase:
        return Icons.workspace_premium;
      case TransactionType.subscription:
        return Icons.star;
      case TransactionType.wheelReward:
        return Icons.casino;
      case TransactionType.shopPurchase:
        return Icons.shopping_bag;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('d MMMM yyyy - HH:mm', 'tr');
    final iconColor = tx.isCredit ? AppColors.accentGreen : AppColors.accentRed;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text(dateFmt.format(tx.date),
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${tx.isCredit ? '+' : '-'}${formatPoints(tx.amount)}',
                style: TextStyle(
                  color: iconColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                formatTl(tx.amount),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GameOfferTile extends StatelessWidget {
  final GameOfferModel game;
  final bool isLoading;
  final VoidCallback onPlay;

  const GameOfferTile({
    super.key,
    required this.game,
    required this.onPlay,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: game.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: game.accent.withOpacity(0.35)),
                ),
                child: Icon(game.icon, color: game.accent, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: game.accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            game.genreLabel,
                            style: TextStyle(
                              color: game.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.timer_outlined,
                            size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 3),
                        Text(
                          game.timeLeft,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.monetization_on,
                          color: AppColors.accentGold, size: 14),
                      const SizedBox(width: 3),
                      Text(
                        '+${formatPoints(game.reward)}',
                        style: const TextStyle(
                          color: AppColors.accentGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        formatTl(game.reward),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  game.requirement,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 38,
                child: ElevatedButton(
                  onPressed: isLoading ? null : onPlay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.download_rounded, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Oyunu İndir & Oyna',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  MAIN SHELL (Bottom Navigation)
// ─────────────────────────────────────────────────────────────

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  Timer? _interstitialTimer;

  final _screens = const [
    HomeScreen(),
    TasksScreen(),
    EarnScreen(),
    WalletScreen(),
    ShopScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Her 5 dakikada normal interstitial (gelir %100 şirket)
    _interstitialTimer = Timer.periodic(kInterstitialInterval, (_) async {
      if (!mounted) return;
      final p = context.read<UserProvider>();
      if (p.isAuthenticated && p.shouldShowPeriodicInterstitial) {
        await p.simulateNormalInterstitial(reason: 'Periyodik geçiş reklamı');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Reklam gösterildi (şirket geliri)'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _interstitialTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      extendBody: true,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF12081F).withOpacity(0.95),
          border: Border(
            top: BorderSide(color: AppColors.glassBorder.withOpacity(0.5)),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: 'Ana Sayfa',
                  isActive: _currentIndex == 0,
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                _NavItem(
                  icon: Icons.assignment_outlined,
                  activeIcon: Icons.assignment,
                  label: 'Görevler',
                  isActive: _currentIndex == 1,
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                _CenterNavItem(
                  isActive: _currentIndex == 2,
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                _NavItem(
                  icon: Icons.account_balance_wallet_outlined,
                  activeIcon: Icons.account_balance_wallet,
                  label: 'Bakiye',
                  isActive: _currentIndex == 3,
                  onTap: () => setState(() => _currentIndex = 3),
                ),
                _NavItem(
                  icon: Icons.storefront_outlined,
                  activeIcon: Icons.storefront,
                  label: 'Mağaza',
                  isActive: _currentIndex == 4,
                  onTap: () => setState(() => _currentIndex = 4),
                ),
                _NavItem(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  label: 'Profil',
                  isActive: _currentIndex == 5,
                  onTap: () => setState(() => _currentIndex = 5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 24,
              color: isActive ? AppColors.primaryPurple : Colors.white54,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isActive ? AppColors.primaryPurple : Colors.white54,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterNavItem extends StatelessWidget {
  final bool isActive;
  final VoidCallback onTap;

  const _CenterNavItem({required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF9B7BFA), Color(0xFF6B4EFF)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryPurple.withOpacity(0.5),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.attach_money, color: Colors.white, size: 28),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  HOME SCREEN
// ─────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Set<String> _loadingTaskIds = {};

  Future<void> _runTask(UserProvider provider, TaskModel task) async {
    setState(() => _loadingTaskIds.add(task.id));
    try {
      await provider.simulateExternalTask(
        title: task.title,
        reward: task.reward,
        taskType: task.type,
      );
    } finally {
      if (mounted) setState(() => _loadingTaskIds.remove(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.user;
    final dailyTasks = mockTasks.take(3).toList();
    final weekdays = ['Pzt', 'Salı', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final todayIndex = DateTime.now().weekday - 1;

    return StarryBackground(
      child: SafeArea(
        child: provider.loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.glassFill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: const Icon(Icons.menu, size: 20),
                      ),
                      GestureDetector(
                        onTap: () => showNotificationsDialog(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.glassFill,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.glassBorder),
                              ),
                              child: const Icon(Icons.notifications_none,
                                  size: 20),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentRed,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Merhaba! 👋',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text.rich(
                    TextSpan(
                      style: TextStyle(color: AppColors.textSecondary),
                      children: [
                        TextSpan(text: 'Görevleri tamamla, '),
                        TextSpan(
                          text: 'ödülleri kazan!',
                          style: TextStyle(color: AppColors.accentGold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GlassCard(
                    gradient: AppColors.purpleCardGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Bakiye',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          formatTl(user?.balance ?? 0),
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatPoints(user?.balance ?? 0),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        const Text('1000 Puan = 1 TL',
                            style: TextStyle(
                                color: AppColors.accentGold, fontSize: 11)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => showWithdrawDialog(context),
                                icon: const Icon(Icons.arrow_upward, size: 16),
                                label: const Text('Para Çek'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'İşlem geçmişi Cüzdan sekmesinde'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.description_outlined,
                                    size: 16),
                                label: const Text('İşlemlerim'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white54),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Etkinlikler',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 10),
                  ...mockEvents.map((e) {
                    final claimed = provider.isEventClaimed(e.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Text(e.badge, style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14)),
                                  Text(e.description,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11)),
                                  Text(
                                    '+${formatPoints(e.rewardPoints)}'
                                    '${e.requiresAd ? ' · 3’lü reklam' : ''}',
                                    style: const TextStyle(
                                      color: AppColors.accentGold,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 36,
                              child: ElevatedButton(
                                onPressed: claimed
                                    ? null
                                    : () async {
                                        final err =
                                            await provider.claimEvent(e);
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(err ??
                                                '+${formatPoints(e.rewardPoints)} kazandın!'),
                                            backgroundColor: err == null
                                                ? AppColors.accentGreen
                                                : AppColors.accentRed,
                                          ),
                                        );
                                      },
                                child: Text(
                                  claimed ? 'Alındı' : 'Al',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Günlük Görevler',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Tümünü Gör',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...dailyTasks.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskTile(
                        task: t,
                        isLoading: _loadingTaskIds.contains(t.id),
                        onStart: () => _runTask(provider, t),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.local_fire_department,
                                color: Colors.orangeAccent),
                            SizedBox(width: 8),
                            Text('7 Günlük Seri',
                                style: TextStyle(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text('Serini koru, bonus kazan!',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (i) {
                            final done = i <= todayIndex;
                            return Column(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: done
                                        ? (i == todayIndex
                                            ? AppColors.accentGold
                                            : AppColors.primaryPurple)
                                        : Colors.white10,
                                  ),
                                  child: Icon(
                                    i == todayIndex
                                        ? Icons.card_giftcard
                                        : Icons.check,
                                    size: 15,
                                    color: done ? Colors.white : Colors.white38,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(weekdays[i],
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary)),
                              ],
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Kazanç Geçmişi',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Tümünü Gör',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  GlassCard(
                    child: Column(
                      children: [
                        if (provider.transactions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text('Henüz işlem yok',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          )
                        else
                          ...provider.transactions
                              .take(3)
                              .map((tx) => TransactionTile(tx: tx)),
                        const Divider(color: AppColors.glassBorder),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Toplam Kazanç',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                            Text(
                              formatPointsAndTl(user?.totalEarnings ?? 0),
                              style: const TextStyle(
                                  color: AppColors.accentGreen,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  TASKS SCREEN
// ─────────────────────────────────────────────────────────────

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final Set<String> _loadingTaskIds = {};

  Future<void> _runTask(UserProvider provider, TaskModel task) async {
    setState(() => _loadingTaskIds.add(task.id));
    try {
      await provider.simulateExternalTask(
        title: task.title,
        reward: task.reward,
        taskType: task.type,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${task.title} tamamlandı! +${formatPoints(task.reward)}'),
            backgroundColor: AppColors.primaryPurple,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingTaskIds.remove(task.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.user;

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Görevler', showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                children: [
                  GlassCard(
                    gradient: AppColors.purpleCardGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Toplam Kazancın',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          formatTl(user?.totalEarnings ?? 0),
                          style: const TextStyle(
                              fontSize: 30, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          formatPoints(user?.totalEarnings ?? 0),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tamamlanan Görev: ${user?.completedTasks ?? 0}',
                          style: const TextStyle(
                              color: AppColors.accentGold, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Tüm Görevler',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Tümünü Gör',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...mockTasks.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaskTile(
                        task: t,
                        isLoading: _loadingTaskIds.contains(t.id),
                        onStart: () => _runTask(provider, t),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  EARN SCREEN (Kazan)
// ─────────────────────────────────────────────────────────────

class EarnScreen extends StatefulWidget {
  const EarnScreen({super.key});

  @override
  State<EarnScreen> createState() => _EarnScreenState();
}

class _EarnScreenState extends State<EarnScreen> {
  final Set<String> _loadingTaskIds = {};
  final Set<String> _loadingGameIds = {};

  Future<void> _runTask(UserProvider provider, TaskModel task) async {
    setState(() => _loadingTaskIds.add(task.id));
    try {
      await provider.simulateExternalTask(
        title: task.title,
        reward: task.reward,
        taskType: task.type,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${task.title} tamamlandı! +${formatPoints(task.reward)}'),
            backgroundColor: AppColors.primaryPurple,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingTaskIds.remove(task.id));
    }
  }

  Future<void> _runGame(UserProvider provider, GameOfferModel game) async {
    setState(() => _loadingGameIds.add(game.id));
    try {
      await provider.simulateExternalTask(
        title: '${game.name} (Oyna-Kazan)',
        reward: game.reward,
        isGame: true,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${game.name} teklifi başlatıldı! +${formatPoints(game.reward)}'),
            backgroundColor: AppColors.primaryPurple,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingGameIds.remove(game.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.user;

    final opportunities = mockTasks
        .where((t) =>
            t.type == TaskType.survey ||
            t.type == TaskType.video ||
            t.type == TaskType.invite ||
            t.type == TaskType.special)
        .toList();

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Kazan', showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                children: [
                  SizedBox(
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          left: 20,
                          top: 0,
                          child: Text(
                            '3',
                            style: TextStyle(
                              fontSize: 90,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryPurple.withOpacity(0.35),
                              height: 1,
                            ),
                          ),
                        ),
                        const Icon(Icons.workspace_premium,
                            size: 110, color: AppColors.accentGold),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple
                                          .withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                        Icons.account_balance_wallet,
                                        size: 16,
                                        color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Bugünkü Kazanç',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 11)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                formatTl(user?.balance ?? 0),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                              Text(
                                formatPoints(user?.balance ?? 0),
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryPurple
                                          .withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.bar_chart,
                                        size: 16, color: Colors.white),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Toplam Potansiyel',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 11)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text('\$ 256.80',
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              const Text('∞ Sınırsız',
                                  style: TextStyle(
                                      color: AppColors.accentGreen,
                                      fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Kazanma Fırsatları',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  ...opportunities.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TaskTile(
                        task: t,
                        isLoading: _loadingTaskIds.contains(t.id),
                        onStart: () => _runTask(provider, t),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.sports_esports,
                            color: AppColors.accentGold, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Oyun Offerwall',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Oyna-Kazan · Oyunu indir, hedefi tamamla, ödülü al',
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...mockGameOffers.map(
                    (g) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GameOfferTile(
                        game: g,
                        isLoading: _loadingGameIds.contains(g.id),
                        onPlay: () => _runGame(provider, g),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  WALLET SCREEN (Cüzdanım / Bakiye)
// ─────────────────────────────────────────────────────────────

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.user;

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Cüzdanım', showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                children: [
                  GlassCard(
                    gradient: AppColors.purpleCardGradient,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Toplam Bakiye',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 13)),
                            Icon(Icons.visibility_outlined,
                                size: 18,
                                color: Colors.white.withOpacity(0.7)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatTl(user?.balance ?? 0),
                          style: const TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          formatPoints(user?.balance ?? 0),
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('1000 Puan = 1 TL',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ActionBtn(
                          icon: Icons.add,
                          label: 'Para Yükle',
                          onTap: () => showDepositDialog(context)),
                      _ActionBtn(
                          icon: Icons.remove,
                          label: 'Para Çek',
                          onTap: () => showWithdrawDialog(context)),
                      _ActionBtn(
                          icon: Icons.swap_horiz,
                          label: 'Transfer',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Transfer özelliği yakında aktif olacak'),
                              ),
                            );
                          }),
                      _ActionBtn(
                          icon: Icons.history,
                          label: 'Geçmiş',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Aşağıda son işlemlerinizi görebilirsiniz'),
                              ),
                            );
                          }),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Reklam & Puan Testi',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text(
                    '1000 Puan = 1 TL · Üçlü set: 200 Puan · Ödüllü geçiş: 50 Puan',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Üçlü ödüllü set: ${provider.tripleRewardedCompleted}/3 tamamlandı',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: provider.tripleRewardedRemaining == 0
                                    ? null
                                    : () async {
                                        final ok = await provider
                                            .watchTripleRewardedSlot();
                                        if (context.mounted && ok) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  '+$kTripleRewardedPoints Puan! (${provider.tripleRewardedCompleted}/3)'),
                                            ),
                                          );
                                        }
                                      },
                                child: const Text('Üçlü Set İzle',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await provider.watchRewardedInterstitial();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            '+$kRewardedInterstitialPoints Puan (ödüllü geçiş)'),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Ödüllü Geçiş',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await provider.simulateNormalInterstitial(
                                      reason: 'Manuel test interstitial');
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Normal geçiş reklamı · gelir %100 şirket'),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Normal Geçiş',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await provider.simulateBannerImpression();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Banner · %80 şirket / %20 gider'),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Banner',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                        if (provider.tripleRewardedCompleted >= 3) ...[
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: provider.resetTripleRewardedSet,
                            child: const Text('Üçlü seti sıfırla',
                                style: TextStyle(
                                    color: AppColors.accentGold, fontSize: 12)),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Gelir dağılımı (simülasyon)',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        Text(
                          'Şirket: ₺${provider.companyRevenueTl.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: AppColors.accentGreen, fontSize: 13),
                        ),
                        Text(
                          'Gider havuzu: ₺${provider.expensePoolTl.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Anket %60/%20/%20 · Oyun %50/%40/%10 · Banner %80/%20 · Geçiş %100 şirket',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Son İşlemler',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      Text('Tümünü Gör',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    child: Column(
                      children: provider.transactions.isEmpty
                          ? [
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Text('Henüz işlem yok',
                                    style: TextStyle(
                                        color: AppColors.textSecondary)),
                              ),
                            ]
                          : provider.transactions
                              .map((tx) => TransactionTile(tx: tx))
                              .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: AppColors.primaryPurple.withOpacity(0.25),
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(icon, color: Colors.white, size: 24),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  SHOP SCREEN (UC / VP / E-Pin / Papara)
// ─────────────────────────────────────────────────────────────

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  ShopCategory? _filter;
  final Set<String> _buying = {};

  Future<void> _buy(ShopProduct p) async {
    setState(() => _buying.add(p.id));
    if (p.adRequirement != AdRequirement.none && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            p.adRequirement == AdRequirement.tripleRewarded
                ? '3’lü ödüllü reklam seti izleniyor…'
                : 'Geçişli reklam izleniyor…',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    final err = await context.read<UserProvider>().purchaseShopProduct(p);
    if (!mounted) return;
    setState(() => _buying.remove(p.id));
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.accentRed),
      );
      return;
    }
    final inv = context.read<UserProvider>().inventory.first;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A0B2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Satın alındı ✓'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(inv.title),
            const SizedBox(height: 8),
            SelectableText(
              inv.code,
              style: const TextStyle(
                color: AppColors.accentGold,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Kod envanterine eklendi. Kopyalayıp ilgili platformda kullan.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final products = _filter == null
        ? mockShopProducts
        : mockShopProducts.where((p) => p.category == _filter).toList();

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Mağaza', showBack: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                gradient: AppColors.purpleCardGradient,
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet,
                        color: Colors.white70, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Harcanabilir bakiye',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                          Text(
                            formatPointsAndTl(provider.balancePoints),
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const LuckyWheelScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.casino,
                          color: AppColors.accentGold, size: 18),
                      label: const Text('Çark',
                          style: TextStyle(color: AppColors.accentGold)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _ShopChip(
                    label: 'Tümü',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  _ShopChip(
                    label: 'IBAN',
                    selected: _filter == ShopCategory.iban,
                    onTap: () => setState(() => _filter = ShopCategory.iban),
                  ),
                  _ShopChip(
                    label: 'UC',
                    selected: _filter == ShopCategory.uc,
                    onTap: () => setState(() => _filter = ShopCategory.uc),
                  ),
                  _ShopChip(
                    label: 'Play Store',
                    selected: _filter == ShopCategory.epin,
                    onTap: () => setState(() => _filter = ShopCategory.epin),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                children: [
                  ...products.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: p.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(p.icon, color: p.accent),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                  Text(p.subtitle,
                                      style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12)),
                                  Text(
                                    formatPointsAndTl(p.pricePoints),
                                    style: const TextStyle(
                                      color: AppColors.accentGold,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 38,
                              child: ElevatedButton(
                                onPressed: _buying.contains(p.id)
                                    ? null
                                    : () => _buy(p),
                                child: _buying.contains(p.id)
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Satın Al',
                                        style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (provider.inventory.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text('Kodlarım / Envanter',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 10),
                    ...provider.inventory.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              SelectableText(
                                item.code,
                                style: const TextStyle(
                                  color: AppColors.accentGold,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1,
                                ),
                              ),
                              Text(
                                DateFormat('d MMM yyyy HH:mm', 'tr')
                                    .format(item.purchasedAt),
                                style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ShopChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primaryPurple,
        backgroundColor: AppColors.glassFill,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: selected ? AppColors.primaryPurple : AppColors.glassBorder,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  LUCKY WHEEL SCREEN
// ─────────────────────────────────────────────────────────────

class LuckyWheelScreen extends StatefulWidget {
  const LuckyWheelScreen({super.key});

  @override
  State<LuckyWheelScreen> createState() => _LuckyWheelScreenState();
}

class _LuckyWheelScreenState extends State<LuckyWheelScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotation;
  bool _spinning = false;
  int? _lastPrize;

  static const _segments = [10, 20, 50, 100, 200, 500, 30, 80];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    _rotation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _spin(UserProvider provider) async {
    if (_spinning || provider.wheelSpinsRemaining <= 0) return;
    setState(() {
      _spinning = true;
      _lastPrize = null;
    });

    final turns = 4 + (DateTime.now().millisecond % 3);
    final segment = DateTime.now().microsecond % _segments.length;
    final end = turns + (segment / _segments.length);

    _rotation = Tween<double>(begin: _rotation.value, end: end).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward(from: 0);

    final prize = await provider.spinWheel();
    await Future.delayed(const Duration(milliseconds: 3200));

    if (!mounted) return;
    setState(() {
      _spinning = false;
      _lastPrize = prize;
    });
    if (prize != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🎡 Tebrikler! +$prize Puan kazandın'),
          backgroundColor: AppColors.accentGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Şans Çarkı', showBack: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  GlassCard(
                    child: Column(
                      children: [
                        Text(
                          'Kalan hak: ${provider.wheelSpinsRemaining}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.accentGold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${provider.vipTier.emoji} ${provider.vipTier.label}'
                          '${provider.hasMonthlySub ? ' · ⭐ Abone +2' : ''}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(height: 20),
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _rotation.value * 6.28318,
                              child: child,
                            );
                          },
                          child: Container(
                            width: 240,
                            height: 240,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const SweepGradient(
                                colors: [
                                  Color(0xFF6B4EFF),
                                  Color(0xFFFFD700),
                                  Color(0xFF9B7BFA),
                                  Color(0xFF2DD4BF),
                                  Color(0xFFFFA24B),
                                  Color(0xFF6B4EFF),
                                ],
                              ),
                              border: Border.all(
                                  color: AppColors.accentGold, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primaryPurple.withOpacity(0.5),
                                  blurRadius: 24,
                                ),
                              ],
                            ),
                            child: const Center(
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor: Color(0xFF1A0B2E),
                                child: Text('🎡',
                                    style: TextStyle(fontSize: 32)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Icon(Icons.arrow_drop_down,
                            color: AppColors.accentGold, size: 36),
                        if (_lastPrize != null)
                          Text(
                            'Son ödül: +$_lastPrize Puan',
                            style: const TextStyle(
                              color: AppColors.accentGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _spinning ||
                                    provider.wheelSpinsRemaining <= 0
                                ? null
                                : () => _spin(provider),
                            child: Text(
                              _spinning
                                  ? 'Çevriliyor...'
                                  : provider.wheelSpinsRemaining <= 0
                                      ? 'Hak kalmadı'
                                      : 'Çarkı Çevir',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: _spinning
                              ? null
                              : () async {
                                  await provider.earnExtraWheelSpinFromAd();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text('Reklam sonrası +1 çark hakkı'),
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.play_circle_outline, size: 18),
                          label: const Text('Reklam izle · +1 hak'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ödül havuzu VIP seviyesine göre değişir. Haklar her gün sıfırlanır.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  PROFILE SCREEN
// ─────────────────────────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final user = provider.user;

    return StarryBackground(
      child: SafeArea(
        child: Column(
          children: [
            const HaikuAppBar(title: 'Profil', showBack: false),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                children: [
                  GlassCard(
                    gradient: AppColors.purpleCardGradient,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: Colors.white24,
                              child: Text(
                                (user?.displayName.isNotEmpty == true
                                        ? user!.displayName[0]
                                        : 'K')
                                    .toUpperCase(),
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user?.displayName ?? 'Kullanıcı Adı',
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      _BadgeChip(
                                        label:
                                            '${provider.vipTier.emoji} ${provider.vipTier.label}',
                                        color: provider.vipTier.badgeColor,
                                      ),
                                      if (provider.hasMonthlySub)
                                        const _BadgeChip(
                                          label: '⭐ Abone',
                                          color: AppColors.accentGold,
                                        ),
                                      if (provider.hasEarlyAccess)
                                        const _BadgeChip(
                                          label: '🚀 Erken Erişim',
                                          color: Color(0xFF7DD3FC),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatItem(
                              icon: Icons.assignment_turned_in,
                              value: '${user?.completedTasks ?? 0}',
                              label: 'Tamamlanan Görev',
                            ),
                            _StatItem(
                              icon: Icons.monetization_on,
                              value: formatTl(user?.totalEarnings ?? 0),
                              label: 'Toplam Kazanç',
                            ),
                            _StatItem(
                              icon: Icons.group,
                              value: '${user?.invitedCount ?? 0}',
                              label: 'Davet Edilen',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Text('VIP & Abonelik',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const Spacer(),
                      Text(
                        'Çark: ${provider.wheelSpinsRemaining} hak',
                        style: const TextStyle(
                            color: AppColors.accentGold, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...[VipTier.bronze, VipTier.gold, VipTier.diamond].map(
                    (tier) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _VipPackageCard(
                        tier: tier,
                        isActive: provider.vipTier == tier,
                        onBuy: () async {
                          final err = await provider.purchaseVip(tier);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err ??
                                  '${tier.emoji} ${tier.label} aktif!'),
                              backgroundColor: err == null
                                  ? AppColors.accentGreen
                                  : AppColors.accentRed,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('⭐ ', style: TextStyle(fontSize: 18)),
                            Text('Aylık Abonelik',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '30 TL/ay · Ek görev slotları · +2 çark hakkı · Abone rozeti',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: provider.hasMonthlySub
                                ? null
                                : () async {
                                    final err = await provider
                                        .purchaseMonthlySubscription();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(err ??
                                            'Aylık abonelik 30 gün aktif!'),
                                        backgroundColor: err == null
                                            ? AppColors.accentGreen
                                            : AppColors.accentRed,
                                      ),
                                    );
                                  },
                            child: Text(
                              provider.hasMonthlySub
                                  ? 'Abonelik Aktif'
                                  : 'Abone Ol · ₺30',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('🚀 Erken Erişim',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: 4),
                        const Text(
                          'Yeni çark, oyun görevleri ve mağaza özelliklerini önce dene. Kazanç garantisi yoktur.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.hasEarlyAccess
                              ? '✓ Erken erişim açık'
                              : 'Altın/Elmas VIP veya kilit açma ile gelir',
                          style: TextStyle(
                            color: provider.hasEarlyAccess
                                ? AppColors.accentGreen
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!provider.hasEarlyAccess)
                          TextButton(
                            onPressed: () async {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      '3’lü reklam + 5.000 puan tahsil ediliyor…'),
                                ),
                              );
                              final err = await provider.unlockEarlyAccess();
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(err ??
                                      'Erken erişim açıldı (−5.000 puan)'),
                                  backgroundColor: err == null
                                      ? AppColors.accentGreen
                                      : AppColors.accentRed,
                                ),
                              );
                            },
                            child: const Text(
                                'Erken erişimi aç · 5.000 Puan + 3 reklam'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GlassCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('🎡 Şans Çarkı',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 15)),
                            const Spacer(),
                            Text(
                              '${provider.wheelSpinsRemaining} hak',
                              style: const TextStyle(
                                  color: AppColors.accentGold,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Normal 1 · Bronz 2 · Altın 3 · Elmas 5 · Abone +2',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const LuckyWheelScreen(),
                                    ),
                                  );
                                },
                                child: const Text('Çark Ekranı'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  await provider.earnExtraWheelSpinFromAd();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Reklam sonrası +1 çark hakkı'),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Reklamla +1',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _MenuTile(
                      icon: Icons.person_outline,
                      title: 'Hesap Bilgileri',
                      onTap: () => showEditProfileDialog(context)),
                  _MenuTile(
                      icon: Icons.credit_card,
                      title: 'Ödeme Yöntemleri',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Papara ve banka hesabı ekleme yakında'),
                          ),
                        );
                      }),
                  _MenuTile(
                      icon: Icons.lock_outline,
                      title: 'Güvenlik',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Hesabınız güvenli · 2FA yakında eklenecek'),
                          ),
                        );
                      }),
                  _MenuTile(
                      icon: Icons.help_outline,
                      title: 'Destek & SSS',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Destek: destek@haiku.app · 7/24 yardımcı oluruz'),
                          ),
                        );
                      }),
                  const SizedBox(height: 8),
                  _MenuTile(
                      icon: Icons.logout,
                      title: 'Çıkış Yap',
                      isDestructive: true,
                      onTap: () {
                        context.read<UserProvider>().logout();
                      }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 22, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
            textAlign: TextAlign.center),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.accentRed : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDestructive
                  ? AppColors.accentRed.withOpacity(0.15)
                  : AppColors.primaryPurple.withOpacity(0.25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(title,
              style: TextStyle(fontWeight: FontWeight.w600, color: color)),
          trailing: Icon(Icons.chevron_right,
              color: isDestructive ? AppColors.accentRed : Colors.white54),
          onTap: onTap,
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _BadgeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _VipPackageCard extends StatelessWidget {
  final VipTier tier;
  final bool isActive;
  final VoidCallback onBuy;

  const _VipPackageCard({
    required this.tier,
    required this.isActive,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${tier.emoji} ', style: const TextStyle(fontSize: 20)),
              Expanded(
                child: Text(
                  tier.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: tier.badgeColor,
                  ),
                ),
              ),
              Text(
                '₺${tier.priceTl.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.accentGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...tier.perks.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ',
                      style: TextStyle(color: AppColors.textSecondary)),
                  Expanded(
                    child: Text(
                      p,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              onPressed: isActive ? null : onBuy,
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive
                    ? Colors.white12
                    : tier.badgeColor.withOpacity(0.85),
                foregroundColor: Colors.white,
              ),
              child: Text(
                isActive ? 'Aktif Paket' : 'Satın Al (bakiye ile)',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
