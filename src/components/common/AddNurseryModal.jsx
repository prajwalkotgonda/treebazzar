import React, { useState } from 'react';
import { 
  X, Store, Check, Sparkles, Lock, Mail, Eye, EyeOff, CheckCircle2, ImagePlus, Trash2, Loader2 
} from 'lucide-react';
import { useLanguage } from '../../context/LanguageContext';
import { BUSINESS_TYPES } from '../../data/businessTypes';
import { useBodyScrollLock } from '../../hooks/useBodyScrollLock';
import { compressAdPhoto, MAX_AD_PHOTO_FILE_SIZE } from '../../utils/adPhoto';
import LocationMapPicker from './LocationMapPicker';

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
    latitude: 16.8524,
    longitude: 74.5815,
    image: '',
    status: 'approved',
    specialties: ['Grafted Fruit Trees', 'Indoor Plants'],
    establishedYear: new Date().getFullYear()
  });

  const [showPassword, setShowPassword] = useState(false);
  const [isCompressingImage, setIsCompressingImage] = useState(false);
  const [imageError, setImageError] = useState('');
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
      image: formData.image.trim() || 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&auto=format&fit=crop&q=80',
      nurseryImages: [formData.image.trim() || 'https://images.unsplash.com/photo-1585320806297-9794b3e4eeae?w=800&auto=format&fit=crop&q=80'],
      facilities: formData.specialties,
      specialties: formData.specialties,
      latitude: Number(formData.latitude) || 16.8524,
      longitude: Number(formData.longitude) || 74.5815,
      location: {
        latitude: Number(formData.latitude) || 16.8524,
        longitude: Number(formData.longitude) || 74.5815
      },
      gpsCoords: `${Number(formData.latitude) || 16.8524}, ${Number(formData.longitude) || 74.5815}`,
      googleMapsUrl: `https://maps.google.com/?q=${Number(formData.latitude) || 16.8524},${Number(formData.longitude) || 74.5815}`,
      paymentStatus: 'trial',
      paymentAmount: 0,
      paymentMethod: 'free_trial',
      createdAt: now.toISOString(),
      updatedAt: now.toISOString()
    };
  };

  const handleImageFileChange = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setImageError('');
    if (!file.type.startsWith('image/')) {
      setImageError(lang === 'mr' ? 'कृपया वैध फोटो फाईल निवडा' : 'Please select a valid image file');
      return;
    }
    if (file.size > MAX_AD_PHOTO_FILE_SIZE) {
      setImageError(lang === 'mr' ? 'फोटो १० MB पेक्षा लहान असावा' : 'Image must be smaller than 10 MB');
      return;
    }

    setIsCompressingImage(true);
    try {
      const base64 = await compressAdPhoto(file);
      setFormData(prev => ({ ...prev, image: `data:image/jpeg;base64,${base64}` }));
    } catch {
      setImageError(lang === 'mr' ? 'फोटो प्रोसेस करताना अडचण आली' : 'Unable to process image');
    } finally {
      setIsCompressingImage(false);
    }
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!validate()) return;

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
                {lang === 'mr' ? 'ट्रीबाझार अधिकृत रोपवाटिका नोंदणी (३ दिवस मोफत ट्रायल)' : 'Official TreeBazzar Nursery Partner Onboarding (3-Day Free Trial)'}
              </p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="w-8 h-8 rounded-lg bg-white/10 hover:bg-white/20 flex items-center justify-center text-white transition-colors"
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

          {/* Pinpoint Location Map (replaces plain Full Address) */}
          <LocationMapPicker
            latitude={formData.latitude}
            longitude={formData.longitude}
            address={formData.address}
            lang={lang}
            onLocationChange={({ latitude: nextLat, longitude: nextLng, address: nextAddr, detectedCity }) => {
              setFormData(prev => ({
                ...prev,
                latitude: nextLat,
                longitude: nextLng,
                ...(nextAddr ? { address: nextAddr } : {}),
                ...(!prev.city.trim() && detectedCity ? { city: detectedCity } : {}),
              }));
            }}
            onAddressChange={(nextAddr) => setFormData(prev => ({ ...prev, address: nextAddr }))}
          />

          {/* Nursery Photo / Image */}
          <div className="p-3.5 rounded-2xl bg-slate-50 border border-slate-200/90 space-y-2.5">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <ImagePlus className="w-3.5 h-3.5 text-[#1E5631]" />
                <span className="text-xs font-extrabold uppercase tracking-wider text-slate-800">
                  {lang === 'mr' ? 'रोपवाटिकेचा फोटो (Image)' : 'Nursery Photo / Image'}
                </span>
              </div>
              {formData.image && (
                <button
                  type="button"
                  onClick={() => setFormData(prev => ({ ...prev, image: '' }))}
                  className="text-[11px] font-bold text-rose-600 hover:text-rose-700 flex items-center gap-1 cursor-pointer"
                >
                  <Trash2 className="w-3 h-3" />
                  <span>{lang === 'mr' ? 'काढा' : 'Remove'}</span>
                </button>
              )}
            </div>

            <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3">
              {formData.image ? (
                <img
                  src={formData.image}
                  alt="Nursery preview"
                  className="w-20 h-16 rounded-xl object-cover border border-slate-200 shrink-0 bg-white"
                />
              ) : (
                <div className="w-20 h-16 rounded-xl border border-dashed border-slate-300 bg-white flex items-center justify-center text-slate-400 shrink-0">
                  <ImagePlus className="w-5 h-5" />
                </div>
              )}

              <div className="flex-1 space-y-2">
                <label className="inline-flex items-center gap-2 px-3 py-2 rounded-xl bg-white border border-slate-200 hover:border-[#2E7D32] text-xs font-bold text-slate-700 cursor-pointer transition-colors">
                  {isCompressingImage ? (
                    <>
                      <Loader2 className="w-3.5 h-3.5 animate-spin text-[#1E5631]" />
                      <span>{lang === 'mr' ? 'फोटो अपलोड होत आहे...' : 'Processing image...'}</span>
                    </>
                  ) : (
                    <>
                      <ImagePlus className="w-3.5 h-3.5 text-[#1E5631]" />
                      <span>{lang === 'mr' ? 'गॅलरीतून फोटो निवडा' : 'Choose Image File'}</span>
                    </>
                  )}
                  <input
                    type="file"
                    accept="image/*"
                    onChange={handleImageFileChange}
                    disabled={isCompressingImage}
                    className="hidden"
                  />
                </label>

                <input
                  type="url"
                  value={formData.image.startsWith('data:') ? '' : formData.image}
                  onChange={(e) => setFormData({ ...formData, image: e.target.value })}
                  placeholder={lang === 'mr' ? 'किंवा फोटोची URL लिंक पेस्ट करा (ऐच्छिक)' : 'Or paste image URL (optional)'}
                  className="w-full text-[11px] px-3 py-2 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
                />
              </div>
            </div>

            {imageError && <p className="text-[11px] text-rose-500 font-medium">{imageError}</p>}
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
          {/* 3-DAY FREE TRIAL SECTION                                       */}
          {/* ============================================================== */}
          <div className="pt-2">
            <div className="bg-gradient-to-br from-emerald-50 via-teal-50 to-white rounded-2xl p-4 border border-emerald-200/80 shadow-sm">
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-center gap-2.5">
                  <div className="w-8 h-8 rounded-xl bg-emerald-600 text-white flex items-center justify-center shrink-0 shadow-sm">
                    <Sparkles className="w-4 h-4" />
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-extrabold text-slate-900 uppercase tracking-wide">
                        {lang === 'mr' ? '३ दिवस मोफत ट्रायल' : '3-Day Free Trial'}
                      </span>
                      <span className="bg-emerald-100 text-emerald-800 text-[10px] font-bold px-2 py-0.5 rounded-full border border-emerald-300">
                        {lang === 'mr' ? 'मोफत सुरू करा' : 'Free Access'}
                      </span>
                    </div>
                    <p className="text-[11px] text-slate-600 mt-0.5">
                      {lang === 'mr' 
                        ? 'रोपवाटिका नोंदणी केल्यावर पहिले ३ दिवस संपूर्ण सुविधा मोफत वापरता येतील.'
                        : 'Start with a 3-day free trial — full catalog listing & direct customer leads.'}
                    </p>
                  </div>
                </div>

                <div className="text-right shrink-0 bg-white px-3 py-1.5 rounded-xl border border-emerald-200 shadow-xs">
                  <div className="text-lg font-black text-[#1E5631] leading-none">
                    {lang === 'mr' ? 'मोफत' : 'FREE'}
                  </div>
                  <div className="text-[9px] text-slate-400 font-bold uppercase tracking-wider mt-0.5">
                    3 Days Trial
                  </div>
                </div>
              </div>

              <div className="mt-3 flex items-center gap-1.5 text-[11px] text-emerald-700 font-semibold px-1">
                <CheckCircle2 className="w-3.5 h-3.5 text-emerald-600 shrink-0" />
                <span>
                  {lang === 'mr'
                    ? 'कोणत्याही पेमेंटशिवाय त्वरित नोंदणी व लॉगिन सुरू होईल'
                    : 'Instant activation with 3-day free trial — no online payment required'}
                </span>
              </div>
            </div>
          </div>

          {/* Submit & Cancel Actions */}
          <div className="pt-4 border-t border-slate-100 flex items-center justify-end gap-3">
            <button
              type="button"
              onClick={onClose}
              className="px-4 py-2.5 rounded-xl border border-slate-200 text-slate-600 hover:bg-slate-100 text-xs font-bold transition-all cursor-pointer"
            >
              {lang === 'mr' ? 'रद्द करा' : 'Cancel'}
            </button>

            <button
              type="submit"
              className="px-5 py-2.5 rounded-xl bg-[#1E5631] hover:bg-[#184729] text-white text-xs font-bold shadow-md shadow-emerald-950/20 transition-all flex items-center gap-2 cursor-pointer"
            >
              <Check className="w-4 h-4 text-emerald-300" />
              <span>{lang === 'mr' ? 'रोपवाटिका जोडा (३ दिवस मोफत ट्रायल)' : 'Register Nursery (Free Trial)'}</span>
            </button>
          </div>
        </form>
      </div>
    </div>
  );
}
