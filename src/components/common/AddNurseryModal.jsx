import React, { useState } from 'react';
import { 
  X, Store, MapPin, Phone, MessageSquare, Check, User, ShieldCheck, 
  CreditCard, Loader2, AlertCircle, CheckCircle2, Sparkles, Lock, RefreshCw, Mail, Eye, EyeOff 
} from 'lucide-react';
import { useLanguage } from '../../context/LanguageContext';
import { FALLBACK_NURSERY_IMAGE } from '../../data/mockData';
import { initiateRazorpayCheckout } from '../../services/razorpay';
import { BUSINESS_TYPES } from '../../data/businessTypes';
import { useBodyScrollLock } from '../../hooks/useBodyScrollLock';

export default function AddNurseryModal({ isOpen, onClose, onAddNursery, cities = [] }) {
  const { lang } = useLanguage();

  const [formData, setFormData] = useState({
    name: '',
    nameMr: '',
    ownerName: '',
    businessType: 'nursery_plants_producer',
    phone: '',
    whatsapp: '',
    email: '',
    password: '',
    city: '',
    address: '',
    status: 'approved',
    specialties: ['Grafted Fruit Trees', 'Indoor Plants'],
    establishedYear: new Date().getFullYear()
  });

  const [showPassword, setShowPassword] = useState(false);

  const [paymentMethod, setPaymentMethod] = useState('razorpay'); // 'razorpay' | 'offline'
  const [isProcessingPayment, setIsProcessingPayment] = useState(false);
  const [paymentError, setPaymentError] = useState(null);
  const [isAuthFailed, setIsAuthFailed] = useState(false);
  const [paymentSuccessData, setPaymentSuccessData] = useState(null);
  const [errors, setErrors] = useState({});

  useBodyScrollLock(isOpen);


  if (!isOpen) return null;

  const validate = () => {
    const errs = {};
    if (!formData.name.trim()) {
      errs.name = lang === 'mr' ? 'रोपवाटिकेचे नाव आवश्यक आहे' : 'Nursery name is required';
    }
    if (!formData.ownerName.trim()) {
      errs.ownerName = lang === 'mr' ? 'मालकाचे नाव आवश्यक आहे' : 'Owner name is required';
    }
    const cleanPhone = formData.phone.replace(/\D/g, '');
    if (!cleanPhone) {
      errs.phone = lang === 'mr' ? 'मोबाईल नंबर आवश्यक आहे' : 'Phone number is required';
    } else if (cleanPhone.length !== 10) {
      errs.phone = lang === 'mr' ? 'मोबाईल नंबर फक्त १० अंकी असावा' : 'Mobile number must be exactly 10 digits';
    }
    if (formData.email.trim() && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email.trim())) {
      errs.email = lang === 'mr' ? 'वैध ईमेल पत्ता टाका' : 'Enter a valid email address';
    }
    if (formData.password && formData.password.length < 6) {
      errs.password = lang === 'mr' ? 'पासवर्ड किमान ६ अक्षरांचा असावा' : 'Password must be at least 6 characters';
    }
    setErrors(errs);
    return Object.keys(errs).length === 0;
  };

  const buildNurseryObject = (paymentInfo = null) => {
    const now = new Date();
    const trialEnd = new Date(now.getTime() + 3 * 24 * 60 * 60 * 1000);
    const hasPaid = Boolean(paymentInfo);

    return {
      id: `nur-${Date.now()}`,
      name: formData.name.trim(),
      nurseryName: formData.name.trim(),
      nameMr: formData.nameMr.trim() || formData.name.trim(),
      ownerName: formData.ownerName.trim(),
      owner: formData.ownerName.trim(),
      businessType: formData.businessType || 'nursery_plants_producer',
      phone: formData.phone.trim().startsWith('+91') ? formData.phone.trim() : `+91 ${formData.phone.trim()}`,
      ownerPhone: formData.phone.trim().startsWith('+91') ? formData.phone.trim() : `+91 ${formData.phone.trim()}`,
      whatsapp: formData.whatsapp.trim() || formData.phone.replace(/\D/g, ''),
      email: formData.email.trim(),
      ownerPassword: formData.password,
      city: formData.city.trim() || 'Maharashtra',
      district: formData.city.trim() || 'Maharashtra',
      address: formData.address.trim() || `${formData.city || 'Maharashtra'}, India`,
      status: hasPaid ? 'approved' : 'trial',
      verified: hasPaid,
      isActive: true,
      isTrialActive: !hasPaid,
      isTrialExpired: false,
      trialDaysTotal: 3,
      trialExtensionsCount: 0,
      trialDaysLeft: 3,
      trialStartDate: now.toISOString(),
      trialEndDate: trialEnd.toISOString(),
      subscriptionPlan: hasPaid ? 'paid_annual' : 'free_trial_3d',
      subscriptionStatus: hasPaid ? 'active' : 'trial',
      isSubscriptionApproved: hasPaid,
      isNew: true,
      isSuspended: false,
      establishedYear: Number(formData.establishedYear) || 2024,
      totalPlants: 0,
      image: 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&auto=format&fit=crop&q=80',
      nurseryImages: ['https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&auto=format&fit=crop&q=80'],
      facilities: formData.specialties,
      specialties: formData.specialties,
      location: { latitude: 16.85, longitude: 74.58 },
      paymentStatus: paymentInfo ? 'paid' : 'trial',
      paymentAmount: paymentInfo ? (paymentInfo.amount || 100) : 0,
      paymentMethod: paymentMethod,
      razorpayPaymentId: paymentInfo?.paymentId || null,
      razorpayOrderId: paymentInfo?.orderId || null,
      paymentVerifiedAt: paymentInfo?.verifiedAt || null,
      createdAt: now.toISOString(),
      updatedAt: now.toISOString()
    };
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!validate()) return;

    // If Razorpay Online Payment selected (₹100 standard or ₹1 testing): trigger Razorpay Standard Checkout
    if (paymentMethod === 'razorpay' || paymentMethod === 'razorpay_test') {
      const chargeAmount = paymentMethod === 'razorpay_test' ? 1 : 100;
      setIsProcessingPayment(true);
      setPaymentError(null);
      setIsAuthFailed(false);

      await initiateRazorpayCheckout({
        amountInRupees: chargeAmount,
        nurseryName: formData.name.trim(),
        ownerName: formData.ownerName.trim(),
        phone: formData.phone.trim(),
        email: formData.email.trim(),
        description: paymentMethod === 'razorpay_test'
          ? 'TreeBazzar Nursery Registration Test (₹1)'
          : 'TreeBazzar Nursery Registration Fee (₹100)',
        onSuccess: (paymentResult) => {
          setIsProcessingPayment(false);
          setPaymentSuccessData(paymentResult);

          const newNursery = buildNurseryObject({ ...paymentResult, amount: chargeAmount });
          onAddNursery(newNursery);

          setTimeout(() => {
            onClose();
          }, 1500);
        },
        onError: (err) => {
          setIsProcessingPayment(false);
          setPaymentError(
            err?.message ||
              (lang === 'mr'
                ? 'पेमेंट अयशस्वी झाले. कृपया पुन्हा प्रयत्न करा.'
                : 'Payment failed. Please try again.')
          );
        },
        onDismiss: () => {
          setIsProcessingPayment(false);
          setPaymentError(
            lang === 'mr'
              ? 'पेमेंट रद्द केले. तुम्ही पुन्हा प्रयत्न करू शकता.'
              : 'Payment was dismissed. You can retry anytime.'
          );
        }
      });
      return;
    }

    // Direct registration (offline / admin override)
    const newNursery = buildNurseryObject(null);
    onAddNursery(newNursery);
    onClose();
  };

  return (
    <div className="fixed inset-0 z-50 overflow-y-auto overscroll-contain bg-slate-900/60 backdrop-blur-sm flex items-start justify-center p-4 sm:p-6">
      <div className="bg-white rounded-2xl max-w-xl w-full shadow-2xl border border-slate-200 overflow-hidden transform transition-all animate-in fade-in zoom-in-95 duration-200 my-auto">
        
        {/* Header */}
        <div className="px-6 py-4 bg-gradient-to-r from-[#1E5631] to-[#2E7D32] text-white flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl bg-white/20 backdrop-blur-md flex items-center justify-center text-white">
              <Store className="w-5 h-5 text-emerald-300" />
            </div>
            <div>
              <h3 className="text-lg font-bold">
                {lang === 'mr' ? 'नवीन रोपवाटिका नोंदणी' : 'Register New Nursery'}
              </h3>
              <p className="text-xs text-emerald-100">
                {lang === 'mr' ? 'ट्रीबाझार अधिकृत रोपवाटिका नोंदणी (शुल्क: ₹१००)' : 'Official TreeBazzar Nursery Partner Onboarding (Fee: ₹100)'}
              </p>
            </div>
          </div>
          <button
            onClick={onClose}
            disabled={isProcessingPayment}
            className="w-8 h-8 rounded-lg bg-white/10 hover:bg-white/20 flex items-center justify-center text-white transition-colors disabled:opacity-50"
          >
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Form Body */}
        <form onSubmit={handleSubmit} className="p-6 space-y-4 max-h-[78vh] overflow-y-auto">
          
          {/* Nursery Name English & Marathi */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'रोपवाटिकेचे नाव (English)' : 'Nursery Name (English)'} <span className="text-rose-500">*</span>
              </label>
              <input
                type="text"
                value={formData.name}
                onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                placeholder="e.g. Shree Ganesh Hi-Tech Nursery"
                className={`w-full text-xs p-3 rounded-xl border ${errors.name ? 'border-rose-400 bg-rose-50' : 'border-slate-200'} focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
              />
              {errors.name && <p className="text-[11px] text-rose-500 mt-1">{errors.name}</p>}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'रोपवाटिकेचे नाव (मराठी)' : 'Nursery Name (मराठी)'}
              </label>
              <input
                type="text"
                value={formData.nameMr}
                onChange={(e) => setFormData({ ...formData, nameMr: e.target.value })}
                placeholder="उदा. श्री गणेश हाय-टेक रोपवाटिका"
                className="w-full text-xs p-3 rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
              />
            </div>
          </div>

          {/* Owner Name & Phone */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'मालकाचे नाव' : 'Owner / Manager Name'} <span className="text-rose-500">*</span>
              </label>
              <input
                type="text"
                value={formData.ownerName}
                onChange={(e) => setFormData({ ...formData, ownerName: e.target.value })}
                placeholder="e.g. Ramesh Patil"
                className={`w-full text-xs p-3 rounded-xl border ${errors.ownerName ? 'border-rose-400 bg-rose-50' : 'border-slate-200'} focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
              />
              {errors.ownerName && <p className="text-[11px] text-rose-500 mt-1">{errors.ownerName}</p>}
            </div>

            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'मोबाईल नंबर' : 'Contact Phone'} <span className="text-rose-500">*</span>
              </label>
              <input
                type="tel"
                value={formData.phone}
                maxLength={10}
                inputMode="numeric"
                onChange={(e) => setFormData({ ...formData, phone: e.target.value.replace(/\D/g, '').slice(0, 10) })}
                placeholder="e.g. 9822012345 (10 digits)"
                className={`w-full text-xs p-3 rounded-xl border ${errors.phone ? 'border-rose-400 bg-rose-50' : 'border-slate-200'} focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
              />
              {errors.phone && <p className="text-[11px] text-rose-500 mt-1">{errors.phone}</p>}
            </div>
          </div>

          {/* Business Type Classification (7 Categories) */}
          <div>
            <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
              {lang === 'mr' ? 'व्यवसाय प्रकार (७ वर्गवारी)' : 'Business Type (7 Classifications)'} <span className="text-rose-500">*</span>
            </label>
            <select
              value={formData.businessType}
              onChange={(e) => setFormData({ ...formData, businessType: e.target.value })}
              className="w-full text-xs p-3 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
            >
              {BUSINESS_TYPES.map(bt => (
                <option key={bt.id} value={bt.id}>
                  {bt.num}. {bt.emoji} {lang === 'mr' ? bt.titleMr : bt.titleEn}
                </option>
              ))}
            </select>
          </div>

          {/* City / District & Approval Status */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'शहर / तालुका / जिल्हा' : 'City / Taluka / District'} <span className="text-rose-500">*</span>
              </label>
              <input
                type="text"
                value={formData.city}
                onChange={(e) => setFormData({ ...formData, city: e.target.value })}
                placeholder={lang === 'mr' ? 'उदा. संगमनेर, अहिल्यानगर, पुणे...' : 'e.g. Sangamner, Pune, Nashik...'}
                className="w-full text-xs p-3 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
              />
            </div>

            <div>
              <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
                {lang === 'mr' ? 'स्थिती (Status)' : 'Status'}
              </label>
              <select
                value={formData.status}
                onChange={(e) => setFormData({ ...formData, status: e.target.value })}
                className="w-full text-xs p-3 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
              >
                <option value="approved">{lang === 'mr' ? 'मंजूर (Approved - Live)' : 'Approved (Live in App)'}</option>
                <option value="pending">{lang === 'mr' ? 'प्रलंबित (Pending Review)' : 'Pending Review'}</option>
              </select>
            </div>
          </div>

          {/* Full Address */}
          <div>
            <label className="block text-xs font-bold uppercase tracking-wider text-slate-700 mb-1">
              {lang === 'mr' ? 'संपूर्ण पत्ता' : 'Full Address'}
            </label>
            <input
              type="text"
              value={formData.address}
              onChange={(e) => setFormData({ ...formData, address: e.target.value })}
              placeholder="e.g. Near Market Yard, Kupwad Road, Sangli"
              className="w-full text-xs p-3 rounded-xl border border-slate-200 focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
            />
          </div>

          {/* Login Credentials (Email & Password) */}
          <div className="p-3.5 rounded-2xl bg-slate-50 border border-slate-200/90 space-y-3">
            <div className="flex items-center gap-2">
              <Lock className="w-3.5 h-3.5 text-[#1E5631]" />
              <span className="text-xs font-extrabold uppercase tracking-wider text-slate-800">
                {lang === 'mr' ? 'रोपवाटिका लॉगिन माहिती (Email & Password)' : 'Nursery Login Credentials'}
              </span>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
              <div>
                <label className="block text-[11px] font-bold uppercase tracking-wider text-slate-600 mb-1">
                  {lang === 'mr' ? 'ईमेल (Email)' : 'Email Address'}
                </label>
                <div className="relative">
                  <Mail className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="email"
                    value={formData.email}
                    onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                    placeholder="nursery@example.com"
                    className={`w-full text-xs pl-8 pr-3 py-2.5 rounded-xl border bg-white ${errors.email ? 'border-rose-400 bg-rose-50' : 'border-slate-200'} focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
                  />
                </div>
                {errors.email && <p className="text-[11px] text-rose-500 mt-1">{errors.email}</p>}
              </div>

              <div>
                <label className="block text-[11px] font-bold uppercase tracking-wider text-slate-600 mb-1">
                  {lang === 'mr' ? 'पासवर्ड (Password)' : 'Password'}
                </label>
                <div className="relative">
                  <Lock className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type={showPassword ? 'text' : 'password'}
                    value={formData.password}
                    onChange={(e) => setFormData({ ...formData, password: e.target.value })}
                    placeholder={lang === 'mr' ? 'किमान ६ अक्षरे' : 'Min 6 characters'}
                    className={`w-full text-xs pl-8 pr-9 py-2.5 rounded-xl border bg-white ${errors.password ? 'border-rose-400 bg-rose-50' : 'border-slate-200'} focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(prev => !prev)}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer"
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                  >
                    {showPassword ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                  </button>
                </div>
                {errors.password && <p className="text-[11px] text-rose-500 mt-1">{errors.password}</p>}
              </div>
            </div>
          </div>

          {/* ============================================================== */}
          {/* RAZORPAY ₹100 REGISTRATION PAYMENT SECTION                     */}
          {/* ============================================================== */}
          <div className="pt-2">
            <div className="bg-gradient-to-br from-emerald-50 via-teal-50 to-white rounded-2xl p-4 border border-emerald-200/80 shadow-sm">
              <div className="flex items-start justify-between gap-3 mb-3">
                <div className="flex items-center gap-2.5">
                  <div className="w-8 h-8 rounded-xl bg-emerald-600 text-white flex items-center justify-center shrink-0 shadow-sm">
                    <CreditCard className="w-4 h-4" />
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-extrabold text-slate-900 uppercase tracking-wide">
                        {lang === 'mr' ? 'नोंदणी व लिस्टिंग फी' : 'Registration & Listing Fee'}
                      </span>
                      <span className="bg-emerald-100 text-emerald-800 text-[10px] font-bold px-2 py-0.5 rounded-full border border-emerald-300">
                        Razorpay Verified
                      </span>
                    </div>
                    <p className="text-[11px] text-slate-600 mt-0.5">
                      {lang === 'mr' 
                        ? '1-वर्ष अधिकृत रोपवाटिका पडताळणी, थेट ग्राहक WhatsApp लीड्स व कॅटलॉग'
                        : '1-Year verified partner listing, direct WhatsApp leads & digital catalog'}
                    </p>
                  </div>
                </div>

                {/* Price Badge */}
                <div className="text-right shrink-0 bg-white px-3 py-1.5 rounded-xl border border-emerald-200 shadow-xs">
                  <div className="text-lg font-black text-[#1E5631] leading-none">
                    {paymentMethod === 'razorpay_test' ? '₹1' : paymentMethod === 'offline' ? '₹0' : '₹100'}
                  </div>
                  <div className="text-[9px] text-slate-400 font-bold uppercase tracking-wider mt-0.5">
                    {paymentMethod === 'razorpay_test' ? 'Test Pay' : paymentMethod === 'offline' ? 'Free Trial' : 'One-time'}
                  </div>
                </div>
              </div>

              {/* Payment Mode Selection */}
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-2 pt-1">
                {/* 1. Razorpay Option (Selected by default) */}
                <label 
                  onClick={() => setPaymentMethod('razorpay')}
                  className={`flex items-center gap-2 p-2.5 rounded-xl border text-xs cursor-pointer transition-all ${
                    paymentMethod === 'razorpay'
                      ? 'border-[#2E7D32] bg-white ring-2 ring-[#2E7D32]/20 font-bold text-slate-900 shadow-sm'
                      : 'border-slate-200 bg-white/60 text-slate-600 hover:bg-white'
                  }`}
                >
                  <input
                    type="radio"
                    name="paymentMethod"
                    value="razorpay"
                    checked={paymentMethod === 'razorpay'}
                    onChange={() => setPaymentMethod('razorpay')}
                    className="accent-[#1E5631] w-3.5 h-3.5"
                  />
                  <div className="truncate">
                    <div className="flex items-center gap-1 truncate">
                      <span>{lang === 'mr' ? 'Razorpay ₹१००' : 'Pay ₹100'}</span>
                      <Sparkles className="w-3 h-3 text-amber-500 shrink-0" />
                    </div>
                    <span className="text-[10px] font-normal text-slate-500 block truncate">
                      UPI, Cards, Netbanking
                    </span>
                  </div>
                </label>

                {/* 2. ₹1 Testing Payment Option */}
                <label 
                  onClick={() => setPaymentMethod('razorpay_test')}
                  className={`flex items-center gap-2 p-2.5 rounded-xl border text-xs cursor-pointer transition-all ${
                    paymentMethod === 'razorpay_test'
                      ? 'border-amber-500 bg-white ring-2 ring-amber-400/25 font-bold text-slate-900 shadow-sm'
                      : 'border-slate-200 bg-white/60 text-slate-600 hover:bg-white'
                  }`}
                >
                  <input
                    type="radio"
                    name="paymentMethod"
                    value="razorpay_test"
                    checked={paymentMethod === 'razorpay_test'}
                    onChange={() => setPaymentMethod('razorpay_test')}
                    className="accent-amber-600 w-3.5 h-3.5"
                  />
                  <div className="truncate">
                    <div className="flex items-center gap-1 truncate">
                      <span>{lang === 'mr' ? 'टेस्टिंग (₹१)' : 'Test Pay (₹1)'}</span>
                    </div>
                    <span className="text-[10px] font-normal text-slate-500 block truncate">
                      Razorpay ₹1 Testing
                    </span>
                  </div>
                </label>

                {/* 3. Offline / Free Trial Testing Option */}
                <label 
                  onClick={() => setPaymentMethod('offline')}
                  className={`flex items-center gap-2 p-2.5 rounded-xl border text-xs cursor-pointer transition-all ${
                    paymentMethod === 'offline'
                      ? 'border-[#2E7D32] bg-white ring-2 ring-[#2E7D32]/20 font-bold text-slate-900 shadow-sm'
                      : 'border-slate-200 bg-white/60 text-slate-600 hover:bg-white'
                  }`}
                >
                  <input
                    type="radio"
                    name="paymentMethod"
                    value="offline"
                    checked={paymentMethod === 'offline'}
                    onChange={() => setPaymentMethod('offline')}
                    className="accent-[#1E5631] w-3.5 h-3.5"
                  />
                  <div className="truncate">
                    <span>{lang === 'mr' ? 'मोफत ट्रायल / टेस्ट' : 'Free Trial / Test'}</span>
                    <span className="text-[10px] font-normal text-slate-500 block truncate">
                      {lang === 'mr' ? 'विना पेमेंट थेट नोंदणी' : 'No Payment (3-Day Trial)'}
                    </span>
                  </div>
                </label>
              </div>

              {/* Secure checkout info pill */}
              <div className="mt-3 flex items-center justify-between text-[11px] text-slate-500 px-1">
                <span className="flex items-center gap-1">
                  <Lock className="w-3 h-3 text-emerald-600" />
                  <span>256-bit Secure Razorpay Checkout</span>
                </span>
                <span className="font-semibold text-emerald-700">
                  Instant Verification
                </span>
              </div>
            </div>

            {/* Error Message */}
            {paymentError && (
              <div className="mt-2.5 flex items-start gap-2 p-3 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs animate-in fade-in">
                <AlertCircle className="w-4 h-4 shrink-0 text-rose-500 mt-0.5" />
                <span className="leading-relaxed font-medium block">{paymentError}</span>
              </div>
            )}

            {/* Success Confirmation */}
            {paymentSuccessData && (
              <div className="mt-2 flex items-center gap-2 p-3 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold animate-in fade-in">
                <CheckCircle2 className="w-4 h-4 shrink-0 text-emerald-600" />
                <span>
                  {lang === 'mr' 
                    ? `Razorpay पेमेंट यशस्वी! (आयडी: ${paymentSuccessData.paymentId}) - रोपवाटिका नोंदणी झाली.` 
                    : `Razorpay payment verified! (ID: ${paymentSuccessData.paymentId}) - Nursery saved.`}
                </span>
              </div>
            )}
          </div>

          {/* Submit & Cancel Actions */}
          <div className="pt-4 border-t border-slate-100 flex items-center justify-end gap-3">
            <button
              type="button"
              onClick={onClose}
              disabled={isProcessingPayment}
              className="px-4 py-2.5 rounded-xl border border-slate-200 text-slate-600 hover:bg-slate-100 text-xs font-bold transition-all disabled:opacity-50 cursor-pointer"
            >
              {lang === 'mr' ? 'रद्द करा' : 'Cancel'}
            </button>

            {(paymentMethod === 'razorpay' || paymentMethod === 'razorpay_test') ? (
              <button
                type="submit"
                disabled={isProcessingPayment}
                className="px-5 py-2.5 rounded-xl bg-gradient-to-r from-[#1E5631] via-[#2E7D32] to-[#1E5631] hover:brightness-110 text-white text-xs font-bold shadow-md shadow-emerald-950/20 transition-all flex items-center gap-2 disabled:opacity-60 cursor-pointer"
              >
                {isProcessingPayment ? (
                  <>
                    <Loader2 className="w-4 h-4 animate-spin text-emerald-200" />
                    <span>{lang === 'mr' ? 'Razorpay उघडत आहे...' : 'Opening Razorpay...'}</span>
                  </>
                ) : (
                  <>
                    <CreditCard className="w-4 h-4 text-emerald-300" />
                    <span>
                      {paymentMethod === 'razorpay_test'
                        ? (lang === 'mr' ? '₹१ टेस्ट पेमेंट व नोंदणी (Razorpay)' : 'Test Pay ₹1 & Register (Razorpay)')
                        : (lang === 'mr' ? '₹१०० भरा आणि नोंदणी करा (Razorpay)' : 'Pay ₹100 & Register (Razorpay)')}
                    </span>
                  </>
                )}
              </button>
            ) : (
              <button
                type="submit"
                className="px-5 py-2.5 rounded-xl bg-[#1E5631] hover:bg-[#184729] text-white text-xs font-bold shadow-md shadow-emerald-950/20 transition-all flex items-center gap-2 cursor-pointer"
              >
                <Check className="w-4 h-4 text-emerald-300" />
                <span>{lang === 'mr' ? 'रोपवाटिका जोडा (थेट)' : 'Save Nursery (Direct)'}</span>
              </button>
            )}
          </div>
        </form>
      </div>
    </div>
  );
}
