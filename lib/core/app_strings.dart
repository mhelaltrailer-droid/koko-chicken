import 'package:flutter/material.dart';

enum AppLang { en, ar }

class AppStrings {
  static const Map<String, Map<AppLang, String>> _t = {
    'startShopping': {AppLang.en: 'Start shopping', AppLang.ar: 'ابدأ التسوق'},
    'login': {AppLang.en: 'Log in', AppLang.ar: 'تسجيل الدخول'},
    'shop': {AppLang.en: 'Shop', AppLang.ar: 'المتجر'},
    'cart': {AppLang.en: 'Cart', AppLang.ar: 'السلة'},
    'orders': {AppLang.en: 'Orders', AppLang.ar: 'الطلبات'},
    'profile': {AppLang.en: 'Profile', AppLang.ar: 'الحساب'},
    'checkout': {AppLang.en: 'Checkout', AppLang.ar: 'إتمام الطلب'},
    'flashOffers': {AppLang.en: 'Flash offers', AppLang.ar: 'عروض سريعة'},
    'placeOrder': {AppLang.en: 'Place order', AppLang.ar: 'تأكيد الطلب'},
    'demoMode': {AppLang.en: 'Demo mode', AppLang.ar: 'وضع تجريبي'},
    'liveMode': {AppLang.en: 'Live mode', AppLang.ar: 'وضع مباشر'},
    'location': {AppLang.en: 'Location', AppLang.ar: 'الموقع'},
    'useMyLocation': {
      AppLang.en: 'Use my location',
      AppLang.ar: 'استخدم موقعي',
    },
    'manualPin': {AppLang.en: 'Manual pin', AppLang.ar: 'تحديد يدوي'},
    'search': {AppLang.en: 'Search', AppLang.ar: 'بحث'},
    'all': {AppLang.en: 'All', AppLang.ar: 'الكل'},
    'addToCart': {AppLang.en: 'Add to cart', AppLang.ar: 'إضافة للسلة'},
    'subtotal': {AppLang.en: 'Subtotal', AppLang.ar: 'الإجمالي'},
    'name': {AppLang.en: 'Name', AppLang.ar: 'الاسم'},
    'phone': {AppLang.en: 'Phone', AppLang.ar: 'الهاتف'},
    'address': {AppLang.en: 'Address', AppLang.ar: 'العنوان'},
    'latitude': {AppLang.en: 'Latitude', AppLang.ar: 'خط العرض'},
    'longitude': {AppLang.en: 'Longitude', AppLang.ar: 'خط الطول'},
    'noOrdersYet': {
      AppLang.en: 'No orders yet',
      AppLang.ar: 'لا توجد طلبات بعد',
    },
    'orderDetails': {AppLang.en: 'Order details', AppLang.ar: 'تفاصيل الطلب'},
    'status': {AppLang.en: 'Status', AppLang.ar: 'الحالة'},
    'customer': {AppLang.en: 'Customer', AppLang.ar: 'العميل'},
    'items': {AppLang.en: 'Items', AppLang.ar: 'العناصر'},
    'openAdminPanel': {
      AppLang.en: 'Open Admin Panel',
      AppLang.ar: 'فتح لوحة الإدارة',
    },
    'admin': {AppLang.en: 'Admin', AppLang.ar: 'الإدارة'},
    'products': {AppLang.en: 'Products', AppLang.ar: 'المنتجات'},
    'users': {AppLang.en: 'Users', AppLang.ar: 'المستخدمون'},
    'customers': {AppLang.en: 'Customers', AppLang.ar: 'العملاء'},
    'stock': {AppLang.en: 'Stock', AppLang.ar: 'المخزون'},
    'districts': {AppLang.en: 'Districts', AppLang.ar: 'المناطق'},
    'offers': {AppLang.en: 'Offers', AppLang.ar: 'العروض'},
    'create': {AppLang.en: 'Create', AppLang.ar: 'إنشاء'},
    'save': {AppLang.en: 'Save', AppLang.ar: 'حفظ'},
    'delete': {AppLang.en: 'Delete', AppLang.ar: 'حذف'},
    'requiredFields': {
      AppLang.en: 'Please fill all required fields',
      AppLang.ar: 'من فضلك املأ جميع الحقول المطلوبة',
    },
    'modeLabel': {AppLang.en: 'Mode', AppLang.ar: 'الوضع'},
  };

  static String tr(String key, AppLang lang) => _t[key]?[lang] ?? key;
}

extension LangContext on BuildContext {
  bool get isAr => Directionality.of(this) == TextDirection.rtl;
}
