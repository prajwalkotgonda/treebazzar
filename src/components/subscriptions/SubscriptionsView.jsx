import React, { useEffect, useMemo, useState } from 'react';
import {
  CreditCard,
  IndianRupee,
  Calendar,
  Clock,
  Save,
  CheckCircle2,
  AlertCircle,
  Loader2,
  Sparkles,
  Store,
  ArrowRight,
  Eye,
  EyeOff
} from 'lucide-react';
import { useLanguage } from '../../context/LanguageContext';
import {
  DEFAULT_SUBSCRIPTION_SETTINGS,
  fetchSubscriptionSettingsFromFirestore,
  subscribeToSubscriptionSettings,
  saveSubscriptionSettingsToFirestore
} from '../../services/firebase';

export default function SubscriptionsView({ nurseries = [], onNavigate, showToast }) {
  const { lang } = useLanguage();

  const [formState, setFormState] = useState({
    planAmount: String(DEFAULT_SUBSCRIPTION_SETTINGS.planAmount),
    planDurationMonths: String(DEFAULT_SUBSCRIPTION_SETTINGS.planDurationMonths),
    trialDays: String(DEFAULT_SUBSCRIPTION_SETTINGS.trialDays),
    showDuration: DEFAULT_SUBSCRIPTION_SETTINGS.showDuration
  });
  const [savedSettings, setSavedSettings] = useState(DEFAULT_SUBSCRIPTION_SETTINGS);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [errors, setErrors] = useState({});
  const [saveSuccess, setSaveSuccess] = useState('');
  const [saveError, setSaveError] = useState('');

  useEffect(() => {
    let active = true;
    let unsubscribe = () => {};

    const applySettings = (settings) => {
      if (!active || !settings) return;
      setSavedSettings(settings);
      setFormState({
        planAmount: String(settings.planAmount),
        planDurationMonths: String(settings.planDurationMonths),
        trialDays: String(settings.trialDays),
        showDuration: settings.showDuration !== false
      });
      setLoading(false);
    };

    fetchSubscriptionSettingsFromFirestore()
      .then(applySettings)
      .catch(() => {
        if (active) setLoading(false);
      });

    subscribeToSubscriptionSettings(
      applySettings,
      () => {
        if (active) setLoading(false);
      }
    ).then((unsub) => {
      if (active && typeof unsub === 'function') {
        unsubscribe = unsub;
      }
    });

    return () => {
      active = false;
      try {
        unsubscribe();
      } catch (e) {}
    };
  }, []);

  const nurseryCounts = useMemo(() => {
    let activePaid = 0;
    let activeTrial = 0;
    let expiredOrPending = 0;

    for (const n of nurseries) {
      if (n.isSuspended || n.status === 'rejected') continue;
      if (n.status === 'approved' && (n.isSubscribed || n.subscriptionStatus === 'active' || n.paymentStatus === 'paid')) {
        activePaid++;
      } else if (n.isTrialActive) {
        activeTrial++;
      } else {
        expiredOrPending++;
      }
    }

    return { activePaid, activeTrial, expiredOrPending };
  }, [nurseries]);

  const validate = () => {
    const nextErrors = {};
    const amount = Number(formState.planAmount);
    const months = Number(formState.planDurationMonths);
    const trial = Number(formState.trialDays);

    if (formState.planAmount === '' || !Number.isFinite(amount) || amount <= 0) {
      nextErrors.planAmount =
        lang === 'mr'
          ? 'सबस्क्रिप्शन शुल्क ० पेक्षा जास्त असावे'
          : 'Plan amount must be greater than 0';
    }

    if (
      formState.planDurationMonths === '' ||
      !Number.isFinite(months) ||
      !Number.isInteger(months) ||
      months < 1
    ) {
      nextErrors.planDurationMonths =
        lang === 'mr'
          ? 'कालावधी किमान १ महिना (पूर्ण अंक) असावा'
          : 'Plan duration must be a whole number of at least 1 month';
    }

    if (
      formState.trialDays === '' ||
      !Number.isFinite(trial) ||
      !Number.isInteger(trial) ||
      trial < 0
    ) {
      nextErrors.trialDays =
        lang === 'mr'
          ? 'फ्री ट्रायल दिवस ० किंवा त्यापेक्षा जास्त असावेत'
          : 'Trial days must be a whole number (0 or more)';
    }

    setErrors(nextErrors);
    return Object.keys(nextErrors).length === 0;
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaveSuccess('');
    setSaveError('');
    if (!validate()) return;

    setSaving(true);
    try {
      const updated = await saveSubscriptionSettingsToFirestore({
        planAmount: Number(formState.planAmount),
        planDurationMonths: Number(formState.planDurationMonths),
        trialDays: Number(formState.trialDays),
        showDuration: formState.showDuration
      });

      setSavedSettings(updated);
      const durationLabel = updated.showDuration
        ? lang === 'mr'
          ? ` / ${updated.planDurationMonths} महिने`
          : ` / ${updated.planDurationMonths} months`
        : lang === 'mr'
          ? ' (कालावधी लपवला)'
          : ' (Duration hidden)';
      const successMsg =
        lang === 'mr'
          ? `सबस्क्रिप्शन प्लॅन सेटिंग्ज सेव्ह झाल्या! (₹${updated.planAmount.toLocaleString('en-IN')}${durationLabel} • ${updated.trialDays} दिवस फ्री ट्रायल)`
          : `Subscription plan settings saved! (₹${updated.planAmount.toLocaleString('en-IN')}${durationLabel} • ${updated.trialDays} days free trial)`;

      setSaveSuccess(successMsg);

      if (showToast) {
        showToast({
          type: 'success',
          title: lang === 'mr' ? 'सेटिंग्ज सेव्ह झाल्या' : 'Subscription Settings Saved',
          message: successMsg
        });
      }
    } catch (err) {
      setSaveError(
        err?.message ||
          (lang === 'mr'
            ? 'सेटिंग्ज सेव्ह करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.'
            : 'Failed to save subscription settings. Please try again.')
      );
    } finally {
      setSaving(false);
    }
  };

  const handleToggleDurationVisibility = async () => {
    if (saving) return;
    const nextShowDuration = !formState.showDuration;
    const prevShowDuration = formState.showDuration;

    setSaveSuccess('');
    setSaveError('');
    setFormState((prev) => ({ ...prev, showDuration: nextShowDuration }));
    setSaving(true);

    try {
      const updated = await saveSubscriptionSettingsToFirestore({
        planAmount: previewAmount,
        planDurationMonths: previewMonths,
        trialDays: previewTrial,
        showDuration: nextShowDuration
      });

      setSavedSettings(updated);
      const msg = nextShowDuration
        ? lang === 'mr'
          ? 'सदस्यता कालावधी अ‍ॅपमध्ये दिसण्यासाठी सेव्ह झाला (Visible).'
          : 'Membership duration is now Visible in the app (saved to Firestore).'
        : lang === 'mr'
          ? 'सदस्यता कालावधी अ‍ॅपमध्ये लपवला गेला (Hidden).'
          : 'Membership duration is now Hidden in the app (saved to Firestore).';

      setSaveSuccess(msg);
      if (showToast) {
        showToast({
          type: 'success',
          title: lang === 'mr' ? 'कालावधी दृश्यमानता अपडेट झाली' : 'Duration Visibility Updated',
          message: msg
        });
      }
    } catch (err) {
      setFormState((prev) => ({ ...prev, showDuration: prevShowDuration }));
      setSaveError(
        err?.message ||
          (lang === 'mr'
            ? 'कालावधी दृश्यमानता सेव्ह करताना अडचण आली. कृपया पुन्हा प्रयत्न करा.'
            : 'Failed to save duration visibility. Please try again.')
      );
    } finally {
      setSaving(false);
    }
  };

  const previewAmount = Number(formState.planAmount) > 0 ? Number(formState.planAmount) : savedSettings.planAmount;
  const previewMonths = Number(formState.planDurationMonths) >= 1 ? Math.floor(Number(formState.planDurationMonths)) : savedSettings.planDurationMonths;
  const previewTrial = Number(formState.trialDays) >= 0 && formState.trialDays !== '' ? Math.floor(Number(formState.trialDays)) : savedSettings.trialDays;
  const previewShowDuration = formState.showDuration !== false;

  return (
    <div className="space-y-6">
      {/* Page Header */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <h2 className="text-xl sm:text-2xl font-black text-slate-900 tracking-tight flex items-center gap-2.5">
            <CreditCard className="w-6 h-6 text-[#1E5631]" />
            <span>{lang === 'mr' ? 'सबस्क्रिप्शन प्लॅन सेटिंग्ज' : 'Subscription Plan Settings'}</span>
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            {lang === 'mr'
              ? 'TreeBazzar मोबाईल अ‍ॅप आणि वेब अ‍ॅडमिनसाठी ग्लोबल सबस्क्रिप्शन दर व ट्रायल कालावधी व्यवस्थापित करा (app_config/subscription).'
              : 'Configure global seller subscription pricing, plan duration, and free trial days synced live with the Flutter mobile app.'}
          </p>
        </div>

        <div className="inline-flex items-center gap-2 px-3 py-1.5 rounded-xl bg-emerald-50 border border-emerald-200 text-[#1E5631] text-xs font-bold self-start sm:self-auto">
          <Sparkles className="w-3.5 h-3.5 text-emerald-600" />
          <span>Firebase Synced: app_config/subscription</span>
        </div>
      </div>

      {/* Main Grid: Edit Form + Live Preview / Stats */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Left 2 Columns: Edit Subscription Plan Settings Card */}
        <div className="lg:col-span-2 bg-white rounded-2xl border border-slate-200 shadow-xs overflow-hidden">
          <div className="px-5 py-4 bg-gradient-to-r from-[#1E5631] to-[#2E7D32] text-white flex items-center justify-between">
            <div className="flex items-center gap-3">
              <div className="w-9 h-9 rounded-xl bg-white/15 flex items-center justify-center">
                <CreditCard className="w-4 h-4 text-emerald-200" />
              </div>
              <div>
                <h3 className="text-sm sm:text-base font-bold">
                  {lang === 'mr' ? 'सबस्क्रिप्शन प्लॅन संपादित करा' : 'Edit Subscription Plan Settings'}
                </h3>
                <p className="text-[11px] text-emerald-100">
                  {lang === 'mr'
                    ? 'येथे केलेले बदल लगेच मोबाईल अ‍ॅपमध्ये लागू होतील'
                    : 'Changes saved here sync directly to app_config/subscription'}
                </p>
              </div>
            </div>

            {savedSettings.updatedAt && (
              <span className="hidden sm:inline-block text-[11px] bg-white/15 px-2.5 py-1 rounded-lg text-emerald-50 font-medium">
                {lang === 'mr' ? 'शेवटचे अपडेट: ' : 'Updated: '}
                {new Date(savedSettings.updatedAt).toLocaleString('en-IN', {
                  day: '2-digit',
                  month: 'short',
                  year: 'numeric',
                  hour: '2-digit',
                  minute: '2-digit'
                })}
              </span>
            )}
          </div>

          {loading ? (
            <div className="p-10 flex items-center justify-center gap-2 text-xs font-semibold text-slate-500">
              <Loader2 className="w-4 h-4 animate-spin text-[#1E5631]" />
              <span>{lang === 'mr' ? 'सध्याच्या सेटिंग्ज लोड होत आहेत...' : 'Loading current subscription settings...'}</span>
            </div>
          ) : (
            <form onSubmit={handleSave} className="p-5 sm:p-6 space-y-5">
              {/* 3 Settings Inputs */}
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
                {/* 1. planAmount */}
                <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200/80 space-y-2">
                  <label className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-slate-700">
                    <IndianRupee className="w-3.5 h-3.5 text-[#1E5631]" />
                    <span>{lang === 'mr' ? 'प्लॅन रक्कम (₹)' : 'Plan Amount (₹)'}</span>
                  </label>
                  <div className="relative">
                    <span className="absolute left-3 top-1/2 -translate-y-1/2 text-xs font-bold text-slate-400">₹</span>
                    <input
                      type="number"
                      min="1"
                      step="1"
                      value={formState.planAmount}
                      onChange={(e) => {
                        setSaveSuccess('');
                        setSaveError('');
                        setFormState({ ...formState, planAmount: e.target.value });
                      }}
                      placeholder="6499"
                      className={`w-full text-sm font-bold pl-7 pr-3 py-2.5 rounded-xl border bg-white ${
                        errors.planAmount ? 'border-rose-400 bg-rose-50' : 'border-slate-200'
                      } focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
                    />
                  </div>
                  <p className="text-[11px] text-slate-500">
                    {lang === 'mr' ? 'Field: planAmount (INR मध्ये)' : 'Field: planAmount (price in INR)'}
                  </p>
                  {errors.planAmount && (
                    <p className="text-[11px] text-rose-600 font-semibold">{errors.planAmount}</p>
                  )}
                </div>

                {/* 2. planDurationMonths */}
                <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200/80 space-y-2">
                  <label className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-slate-700">
                    <Calendar className="w-3.5 h-3.5 text-[#1E5631]" />
                    <span>{lang === 'mr' ? 'प्लॅन कालावधी (महिने)' : 'Duration (Months)'}</span>
                  </label>
                  <input
                    type="number"
                    min="1"
                    step="1"
                    value={formState.planDurationMonths}
                    onChange={(e) => {
                      setSaveSuccess('');
                      setSaveError('');
                      setFormState({ ...formState, planDurationMonths: e.target.value });
                    }}
                    placeholder="6"
                    className={`w-full text-sm font-bold px-3 py-2.5 rounded-xl border bg-white ${
                      errors.planDurationMonths ? 'border-rose-400 bg-rose-50' : 'border-slate-200'
                    } focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
                  />
                  <p className="text-[11px] text-slate-500">
                    {lang === 'mr' ? 'Field: planDurationMonths (किमान १)' : 'Field: planDurationMonths (min 1)'}
                  </p>
                  {errors.planDurationMonths && (
                    <p className="text-[11px] text-rose-600 font-semibold">{errors.planDurationMonths}</p>
                  )}
                </div>

                {/* 3. trialDays */}
                <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200/80 space-y-2">
                  <label className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-slate-700">
                    <Clock className="w-3.5 h-3.5 text-[#1E5631]" />
                    <span>{lang === 'mr' ? 'फ्री ट्रायल दिवस' : 'Free Trial Days'}</span>
                  </label>
                  <input
                    type="number"
                    min="0"
                    step="1"
                    value={formState.trialDays}
                    onChange={(e) => {
                      setSaveSuccess('');
                      setSaveError('');
                      setFormState({ ...formState, trialDays: e.target.value });
                    }}
                    placeholder="3"
                    className={`w-full text-sm font-bold px-3 py-2.5 rounded-xl border bg-white ${
                      errors.trialDays ? 'border-rose-400 bg-rose-50' : 'border-slate-200'
                    } focus:outline-none focus:ring-2 focus:ring-[#2E7D32]`}
                  />
                  <p className="text-[11px] text-slate-500">
                    {lang === 'mr' ? 'Field: trialDays (नवीन विक्रेत्यांसाठी)' : 'Field: trialDays (for new sellers)'}
                  </p>
                  {errors.trialDays && (
                    <p className="text-[11px] text-rose-600 font-semibold">{errors.trialDays}</p>
                  )}
                </div>
              </div>

              {/* 4. showDuration Visibility Toggle */}
              <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200/80 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div className="space-y-1">
                  <div className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-slate-700">
                    {formState.showDuration ? (
                      <Eye className="w-3.5 h-3.5 text-[#1E5631]" />
                    ) : (
                      <EyeOff className="w-3.5 h-3.5 text-amber-600" />
                    )}
                    <span>{lang === 'mr' ? 'कालावधी दृश्यमानता (Duration Visibility)' : 'Membership Duration Visibility'}</span>
                  </div>
                  <p className="text-[11px] text-slate-500">
                    {formState.showDuration
                      ? lang === 'mr'
                        ? `मोबाईल अ‍ॅपमध्ये "${previewMonths} महिने प्रीमियम सदस्यता" असे दिसेल.`
                        : `Visible in app: "${previewMonths} Months Premium Membership" with / ${previewMonths} months.`
                      : lang === 'mr'
                        ? 'मोबाईल अ‍ॅपमध्ये कालावधी लपवून फक्त "प्रीमियम सदस्यता" असे दिसेल.'
                        : 'Hidden in app: Shows "Premium Membership" without duration details.'}
                  </p>
                  <p className="text-[10px] text-slate-400">
                    Field: showDuration ({formState.showDuration ? 'true — Visible' : 'false — Hidden'})
                  </p>
                </div>

                <button
                  type="button"
                  role="switch"
                  aria-checked={formState.showDuration}
                  disabled={saving}
                  onClick={handleToggleDurationVisibility}
                  className={`inline-flex items-center gap-2.5 px-3.5 py-2 rounded-xl border text-xs font-bold transition-all cursor-pointer shrink-0 self-start sm:self-center disabled:opacity-60 ${
                    formState.showDuration
                      ? 'bg-emerald-50 border-emerald-200 text-[#1E5631]'
                      : 'bg-amber-50 border-amber-200 text-amber-800'
                  }`}
                >
                  <span
                    className={`relative inline-flex h-5 w-9 items-center rounded-full transition-colors ${
                      formState.showDuration ? 'bg-[#1E5631]' : 'bg-slate-300'
                    }`}
                  >
                    <span
                      className={`inline-block h-3.5 w-3.5 transform rounded-full bg-white transition-transform ${
                        formState.showDuration ? 'translate-x-4' : 'translate-x-1'
                      }`}
                    />
                  </span>
                  <span>
                    {formState.showDuration
                      ? lang === 'mr'
                        ? 'कालावधी दाखवा (Visible)'
                        : 'Visible'
                      : lang === 'mr'
                        ? 'कालावधी लपवा (Hidden)'
                        : 'Hidden'}
                  </span>
                </button>
              </div>

              {/* Success Confirmation Banner */}
              {saveSuccess && (
                <div
                  role="status"
                  className="p-3.5 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-800 text-xs font-bold flex items-start gap-2.5"
                >
                  <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0 mt-0.5" />
                  <span>{saveSuccess}</span>
                </div>
              )}

              {/* Error Banner */}
              {saveError && (
                <div
                  role="alert"
                  className="p-3.5 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs font-bold flex items-start gap-2.5"
                >
                  <AlertCircle className="w-4 h-4 text-rose-600 shrink-0 mt-0.5" />
                  <span>{saveError}</span>
                </div>
              )}

              {/* Save Action Bar */}
              <div className="pt-3 border-t border-slate-100 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <p className="text-[11px] text-slate-500">
                  {lang === 'mr'
                    ? 'सेव्ह केल्यावर Firestore मध्ये merge: true सह अपडेट होईल.'
                    : 'Updates app_config/subscription in Firestore using merge: true.'}
                </p>

                <button
                  type="submit"
                  disabled={saving}
                  className="px-5 py-2.5 rounded-xl bg-[#1E5631] hover:bg-[#184729] text-white text-xs font-bold shadow-md shadow-emerald-950/15 transition-all flex items-center justify-center gap-2 cursor-pointer disabled:opacity-60"
                >
                  {saving ? (
                    <>
                      <Loader2 className="w-4 h-4 animate-spin text-emerald-200" />
                      <span>{lang === 'mr' ? 'सेव्ह होत आहे...' : 'Saving...'}</span>
                    </>
                  ) : (
                    <>
                      <Save className="w-4 h-4 text-emerald-300" />
                      <span>{lang === 'mr' ? 'सेटिंग्ज सेव्ह करा (Save)' : 'Save Settings'}</span>
                    </>
                  )}
                </button>
              </div>
            </form>
          )}
        </div>

        {/* Right Column: Live Plan Preview & Nursery Subscription Summary */}
        <div className="space-y-4">
          {/* Live Mobile App Plan Preview */}
          <div className="bg-gradient-to-br from-emerald-50 via-white to-teal-50 rounded-2xl border border-emerald-200 p-5 shadow-xs space-y-3">
            <div className="flex items-center justify-between">
              <span className="text-[11px] font-extrabold uppercase tracking-wider text-[#1E5631]">
                {lang === 'mr' ? 'सध्याचा प्लॅन प्रीव्ह्यू' : 'Active Plan Preview'}
              </span>
              <span className="px-2 py-0.5 rounded-full text-[10px] font-bold bg-emerald-100 text-emerald-800 border border-emerald-200">
                Live Sync
              </span>
            </div>

            <p className="text-xs font-bold text-[#1E5631]">
              {previewShowDuration
                ? lang === 'mr'
                  ? `${previewMonths} महिने प्रीमियम सदस्यता`
                  : `${previewMonths} Months Premium Membership`
                : lang === 'mr'
                  ? 'प्रीमियम सदस्यता'
                  : 'Premium Membership'}
            </p>

            <div className="flex items-baseline gap-1.5">
              <span className="text-3xl font-black text-slate-900">
                ₹{previewAmount.toLocaleString('en-IN')}
              </span>
              {previewShowDuration && (
                <span className="text-xs font-semibold text-slate-500">
                  / {previewMonths} {lang === 'mr' ? 'महिने' : previewMonths === 1 ? 'month' : 'months'}
                </span>
              )}
            </div>

            <div className="pt-2 border-t border-emerald-200/70 space-y-1.5 text-xs text-slate-700">
              <div className="flex items-center justify-between">
                <span className="text-slate-500">{lang === 'mr' ? 'फ्री ट्रायल:' : 'Free Trial:'}</span>
                <span className="font-bold text-[#1E5631]">
                  {previewTrial} {lang === 'mr' ? 'दिवस' : previewTrial === 1 ? 'day' : 'days'}
                </span>
              </div>
              {previewShowDuration && (
                <div className="flex items-center justify-between">
                  <span className="text-slate-500">{lang === 'mr' ? 'प्रति महिना खर्च:' : 'Effective Monthly:'}</span>
                  <span className="font-bold text-slate-800">
                    ₹{Math.round(previewAmount / Math.max(1, previewMonths)).toLocaleString('en-IN')}/mo
                  </span>
                </div>
              )}
            </div>
          </div>

          {/* Nursery Subscription Overview Card */}
          <div className="bg-white rounded-2xl border border-slate-200 p-5 shadow-xs space-y-3">
            <div className="flex items-center justify-between">
              <h4 className="text-xs font-extrabold uppercase tracking-wider text-slate-700 flex items-center gap-1.5">
                <Store className="w-3.5 h-3.5 text-[#1E5631]" />
                <span>{lang === 'mr' ? 'नर्सरी सबस्क्रिप्शन स्थिती' : 'Nursery Subscriptions'}</span>
              </h4>
            </div>

            <div className="space-y-2 text-xs">
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-emerald-50 border border-emerald-100">
                <span className="font-semibold text-emerald-900">
                  {lang === 'mr' ? 'सक्रिय पेड प्लॅन' : 'Active Paid Plans'}
                </span>
                <span className="font-black text-[#1E5631]">{nurseryCounts.activePaid}</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-blue-50 border border-blue-100">
                <span className="font-semibold text-blue-900">
                  {lang === 'mr' ? 'फ्री ट्रायल सुरू' : 'In Free Trial'}
                </span>
                <span className="font-black text-blue-700">{nurseryCounts.activeTrial}</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-xl bg-amber-50 border border-amber-100">
                <span className="font-semibold text-amber-900">
                  {lang === 'mr' ? 'सबस्क्रिप्शन प्रलंबित' : 'Needs Subscription'}
                </span>
                <span className="font-black text-amber-700">{nurseryCounts.expiredOrPending}</span>
              </div>
            </div>

            {onNavigate && (
              <button
                type="button"
                onClick={() => onNavigate('nurseries')}
                className="w-full py-2 px-3 rounded-xl border border-slate-200 hover:border-[#2E7D32] hover:bg-emerald-50/50 text-xs font-bold text-slate-700 hover:text-[#1E5631] flex items-center justify-center gap-1.5 transition-colors cursor-pointer"
              >
                <span>{lang === 'mr' ? 'नर्सरी व्यवस्थापन पहा' : 'Manage Nursery Plans'}</span>
                <ArrowRight className="w-3.5 h-3.5" />
              </button>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
