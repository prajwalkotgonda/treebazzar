import React, { useState, useMemo } from 'react';
import { 
  Users, Search, Plus, Eye, Edit2, Trash2, MapPin, 
  Phone, Mail, MessageCircle, IndianRupee, ShoppingBag
} from 'lucide-react';
import { useLanguage } from '../../context/LanguageContext';
import AddCustomerModal from '../common/AddCustomerModal';
import EditCustomerModal from '../common/EditCustomerModal';
import CustomerDetailsModal from '../common/CustomerDetailsModal';
import DeleteConfirmModal from '../common/DeleteConfirmModal';

export default function CustomersView({ 
  customers = [], 
  orders = [], 
  cities = [], 
  onAddCustomer, 
  onEditCustomer, 
  onDeleteCustomer, 
  searchQuery = '' 
}) {
  const { lang, t } = useLanguage();

  const [localSearch, setLocalSearch] = useState('');
  const [selectedCity, setSelectedCity] = useState('all');
  const [roleFilter, setRoleFilter] = useState('all'); // 'all' | 'customer' | 'nurseryAdmin'

  // Modals state
  const [addCustomerOpen, setAddCustomerOpen] = useState(false);
  const [editingCustomer, setEditingCustomer] = useState(null);
  const [viewingCustomer, setViewingCustomer] = useState(null);
  const [deletingCustomer, setDeletingCustomer] = useState(null);

  const isOwnerRecord = (c) => c?.userType === 'nurseryAdmin' || c?.role === 'nurseryAdmin' || String(c?.id || '').startsWith('owner_');

  const roleCounts = useMemo(() => {
    let owners = 0;
    let buyers = 0;
    for (const c of customers) {
      if (isOwnerRecord(c)) owners++;
      else buyers++;
    }
    return { all: customers.length, customer: buyers, nurseryAdmin: owners };
  }, [customers]);

  // Available cities dynamically extracted from actual customers
  const availableCities = useMemo(() => {
    const unique = Array.from(new Set(customers.map(c => c.city).filter(Boolean))).sort();
    return unique.map(c => ({ value: c, label: c }));
  }, [customers]);

  // Filtered customers
  const filteredCustomers = useMemo(() => {
    const q = (localSearch || searchQuery).toLowerCase().trim();

    return customers.filter(customer => {
      // 0. Role filter (All / Customer / Nursery Owner)
      if (roleFilter === 'nurseryAdmin' && !isOwnerRecord(customer)) return false;
      if (roleFilter === 'customer' && isOwnerRecord(customer)) return false;

      // 1. City filter
      if (selectedCity !== 'all' && customer.city?.toLowerCase() !== selectedCity.toLowerCase()) {
        return false;
      }

      // 2. Search query (matches name, nurseryName, phone, address, email, city)
      if (q) {
        const name = (customer.name || '').toLowerCase();
        const nurseryName = (customer.nurseryName || '').toLowerCase();
        const phone = (customer.phone || '').toLowerCase();
        const address = (customer.address || '').toLowerCase();
        const email = (customer.email || '').toLowerCase();
        const city = (customer.city || '').toLowerCase();

        return name.includes(q) || nurseryName.includes(q) || phone.includes(q) || address.includes(q) || email.includes(q) || city.includes(q);
      }

      return true;
    });
  }, [customers, roleFilter, selectedCity, localSearch, searchQuery]);

  return (
    <div className="space-y-5">
      
      {/* Header Strip & Add Customer Button */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <h2 className="text-xl sm:text-2xl font-black text-slate-900 tracking-tight flex items-center gap-2">
            <Users className="w-6 h-6 text-[#1E5631]" />
            {t('customersTitle') || 'Customers Management'}
          </h2>
          <p className="text-xs text-slate-500 mt-0.5">
            {t('customersSubtitle') || 'Direct directory of farmers, garden owners, and nursery buyers.'}
          </p>
        </div>

        <button
          onClick={() => setAddCustomerOpen(true)}
          className="px-4 py-2 rounded-xl bg-[#1E5631] hover:bg-[#2E7D32] text-white text-xs font-bold flex items-center gap-2 shadow-xs transition-colors self-start sm:self-auto cursor-pointer active:scale-95"
        >
          <Plus className="w-4 h-4" />
          <span>{lang === 'mr' ? '+ नवीन ग्राहक जोडा' : '+ Add Customer'}</span>
        </button>
      </div>

      {/* Filter and Search Bar */}
      <div className="bg-white p-3 sm:p-4 rounded-2xl border border-slate-200 shadow-xs flex flex-col lg:flex-row items-stretch lg:items-center justify-between gap-3">
        
        {/* Role Filter Pills (All / Customers / Nursery Owners) */}
        <div className="flex flex-wrap items-center gap-1.5 text-xs font-bold">
          <button
            type="button"
            onClick={() => setRoleFilter('all')}
            className={`px-3 py-1.5 rounded-xl border transition-colors cursor-pointer ${
              roleFilter === 'all'
                ? 'bg-[#1E5631] text-white border-[#1E5631] shadow-xs'
                : 'bg-slate-50 text-slate-600 border-slate-200 hover:bg-slate-100'
            }`}
          >
            {lang === 'mr' ? 'सर्व' : 'All'} ({roleCounts.all})
          </button>

          <button
            type="button"
            onClick={() => setRoleFilter('customer')}
            className={`px-3 py-1.5 rounded-xl border transition-colors cursor-pointer ${
              roleFilter === 'customer'
                ? 'bg-emerald-700 text-white border-emerald-700 shadow-xs'
                : 'bg-emerald-50/70 text-emerald-800 border-emerald-200 hover:bg-emerald-100/70'
            }`}
          >
            {lang === 'mr' ? 'ग्राहक (Customers)' : 'Customers'} ({roleCounts.customer})
          </button>

          <button
            type="button"
            onClick={() => setRoleFilter('nurseryAdmin')}
            className={`px-3 py-1.5 rounded-xl border transition-colors cursor-pointer ${
              roleFilter === 'nurseryAdmin'
                ? 'bg-amber-600 text-white border-amber-600 shadow-xs'
                : 'bg-amber-50/80 text-amber-800 border-amber-200 hover:bg-amber-100/80'
            }`}
          >
            {lang === 'mr' ? 'नर्सरी मालक (Nursery Owners)' : 'Nursery Owners'} ({roleCounts.nurseryAdmin})
          </button>
        </div>

        {/* City Filter & Search Bar */}
        <div className="flex items-center gap-2">
          <select
            value={selectedCity}
            onChange={e => setSelectedCity(e.target.value)}
            className="px-3 py-1.5 text-xs rounded-xl border border-slate-200 bg-white text-slate-700 focus:outline-hidden focus:border-[#2E7D32]"
          >
            <option value="all">{lang === 'mr' ? 'सर्व शहरे' : 'All Cities'}</option>
            {availableCities.map(c => (
              <option key={c.value} value={c.value}>
                {c.label}
              </option>
            ))}
          </select>

          <div className="relative flex-1 sm:w-56">
            <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              placeholder={lang === 'mr' ? 'नाव, फोन, शहर शोधा...' : 'Search customer...'}
              value={localSearch}
              onChange={e => setLocalSearch(e.target.value)}
              className="w-full pl-8 pr-3 py-1.5 text-xs rounded-xl border border-slate-200 focus:outline-hidden focus:border-[#2E7D32]"
            />
          </div>
        </div>

      </div>

      {/* Customers Table */}
      <div className="bg-white rounded-2xl border border-slate-200 shadow-xs overflow-hidden">
        
        {filteredCustomers.length > 0 ? (
          <div className="overflow-x-auto">
            <table className="w-full text-xs text-left">
              <thead className="bg-slate-50 text-slate-600 font-bold border-b border-slate-200">
                <tr>
                  <th className="py-3 px-4">{lang === 'mr' ? 'वापरकर्ता / ग्राहक' : 'User / Customer'}</th>
                  <th className="py-3 px-4">{lang === 'mr' ? 'मोबाईल नंबर' : 'Mobile No.'}</th>
                  <th className="py-3 px-4">{lang === 'mr' ? 'पत्ता (Address)' : 'Full Address'}</th>
                  <th className="py-3 px-4">{t('thCity') || 'City / Region'}</th>
                  <th className="py-3 px-4 text-center">{t('thTotalOrders') || 'Orders'}</th>
                  <th className="py-3 px-4">{t('thJoinedDate') || 'Member Since'}</th>
                  <th className="py-3 px-4 text-right">{lang === 'mr' ? 'कृती (Actions)' : 'Actions'}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {filteredCustomers.map(customer => {
                  const cleanPhone = customer.phone?.replace(/\D/g, '');
                  // Count orders for this customer from current orders list
                  const customerOrdersCount = orders.filter(
                    o => o.customerName?.toLowerCase() === customer.name?.toLowerCase() ||
                         o.customerPhone?.replace(/\D/g, '') === cleanPhone
                  ).length || customer.totalOrders || 0;

                  return (
                    <tr key={customer.id} className="hover:bg-slate-50/80 transition-colors">
                      
                      {/* Name & Notes */}
                      <td className="py-3 px-4">
                        <div className="flex items-center gap-3">
                          <div className="w-8 h-8 rounded-lg bg-emerald-50 text-[#1E5631] flex items-center justify-center font-bold text-xs shrink-0">
                            {(customer.name || 'C').charAt(0)}
                          </div>
                          <div className="min-w-0">
                            <div className="flex items-center gap-1.5 flex-wrap">
                              <p className="font-bold text-slate-900 truncate">
                                {customer.name}
                              </p>
                              {isOwnerRecord(customer) ? (
                                <span className="px-1.5 py-0.5 rounded-md text-[10px] font-bold bg-amber-50 text-amber-700 border border-amber-200 shrink-0">
                                  {lang === 'mr' ? 'नर्सरी मालक' : 'Nursery Owner'}
                                </span>
                              ) : customer.isRegisteredUser ? (
                                <span className="px-1.5 py-0.5 rounded-md text-[10px] font-bold bg-emerald-50 text-emerald-700 border border-emerald-200 shrink-0">
                                  {lang === 'mr' ? 'ग्राहक (नोंदणीकृत)' : 'Customer'}
                                </span>
                              ) : null}
                            </div>
                            {customer.nurseryName ? (
                              <p className="text-[11px] font-medium text-amber-700 truncate max-w-[220px]">
                                🌿 {customer.nurseryName}
                              </p>
                            ) : customer.email ? (
                              <p className="text-[11px] text-slate-400 truncate max-w-[200px]">
                                {customer.email}
                              </p>
                            ) : customer.notes && !/mango|guava|citrus|pomegranate|orchard|timber|sapling|plant/i.test(customer.notes) ? (
                              <p className="text-[11px] text-slate-400 truncate max-w-[200px]">
                                {customer.notes}
                              </p>
                            ) : null}
                          </div>
                        </div>
                      </td>

                      {/* Phone & Direct WhatsApp */}
                      <td className="py-3 px-4">
                        <div className="flex items-center gap-2">
                          <span className="font-mono text-slate-700 font-bold whitespace-nowrap">+91 {customer.phone}</span>
                          {cleanPhone && (
                            <div className="flex items-center gap-1">
                              <a
                                href={`tel:${cleanPhone}`}
                                title={lang === 'mr' ? 'थेट कॉल करा' : 'Call'}
                                className="p-1 rounded-md bg-slate-100 text-slate-700 hover:bg-slate-200 transition-colors"
                              >
                                <Phone className="w-3 h-3 text-[#1E5631]" />
                              </a>
                              <a
                                href={`https://wa.me/91${cleanPhone.slice(-10)}?text=${encodeURIComponent(`नमस्कार ${customer.name}, TreeBazzar कडून संपर्क करत आहोत.`)}`}
                                target="_blank"
                                rel="noreferrer"
                                className="p-1 rounded-md bg-emerald-50 text-emerald-700 hover:bg-emerald-100 transition-colors border border-emerald-200"
                                title="WhatsApp"
                              >
                                <MessageCircle className="w-3 h-3 text-[#2E7D32]" />
                              </a>
                            </div>
                          )}
                        </div>
                      </td>

                      {/* Full Address */}
                      <td className="py-3 px-4 text-slate-700">
                        <div className="flex items-start gap-1.5 max-w-xs">
                          <MapPin className="w-3.5 h-3.5 text-[#2E7D32] shrink-0 mt-0.5" />
                          <span className="line-clamp-2 text-xs leading-snug">
                            {customer.address || customer.city || (lang === 'mr' ? 'पत्ता उपलब्ध नाही' : 'Address not specified')}
                          </span>
                        </div>
                      </td>

                      {/* City */}
                      <td className="py-3 px-4 text-slate-700 font-medium">
                        <span className="inline-block px-2 py-0.5 rounded-md text-[11px] bg-slate-100 text-slate-700 font-semibold">
                          {customer.city || 'N/A'}
                        </span>
                      </td>

                      {/* Total Orders */}
                      <td className="py-3 px-4 text-center">
                        <span className="inline-block px-2 py-0.5 rounded-full text-xs font-bold bg-slate-100 text-slate-700">
                          {customerOrdersCount}
                        </span>
                      </td>

                      {/* Joined Date */}
                      <td className="py-3 px-4 text-slate-500 text-[11px]">
                        {customer.joinedDate || '—'}
                      </td>

                      {/* Actions */}
                      <td className="py-3 px-4 text-right">
                        <div className="flex items-center justify-end gap-1.5">
                          
                          {/* View Customer Details & Order History */}
                          <button
                            onClick={() => setViewingCustomer(customer)}
                            title={t('btnViewDetails') || 'View Details'}
                            className="p-1.5 rounded-lg border border-slate-200 text-slate-600 hover:text-slate-900 hover:bg-slate-100 transition-colors cursor-pointer"
                          >
                            <Eye className="w-3.5 h-3.5" />
                          </button>

                          {/* Edit Customer */}
                          <button
                            onClick={() => setEditingCustomer(customer)}
                            title={t('btnEdit') || 'Edit'}
                            className="p-1.5 rounded-lg border border-slate-200 text-slate-600 hover:text-[#1E5631] hover:bg-emerald-50 hover:border-emerald-200 transition-colors cursor-pointer"
                          >
                            <Edit2 className="w-3.5 h-3.5" />
                          </button>

                          {/* Delete Customer */}
                          <button
                            onClick={() => setDeletingCustomer(customer)}
                            title={t('btnDelete') || 'Delete'}
                            className="p-1.5 rounded-lg border border-slate-200 text-slate-400 hover:text-rose-600 hover:bg-rose-50 hover:border-rose-200 transition-colors cursor-pointer"
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                          </button>

                        </div>
                      </td>

                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        ) : (
          <div className="py-12 text-center text-slate-400">
            <Users className="w-10 h-10 mx-auto mb-2 text-slate-300" />
            <p className="text-xs font-bold text-slate-600">
              {lang === 'mr' ? 'कोणतेही ग्राहक सापडले नाहीत' : 'No customers found'}
            </p>
            <p className="text-[11px] text-slate-400 mt-0.5">
              {lang === 'mr' ? 'नवीन ग्राहक जोडण्यासाठी वरील बटणावर क्लिक करा.' : 'Click "+ Add Customer" above to register a buyer profile.'}
            </p>
          </div>
        )}

      </div>

      {/* Modals */}
      {/* 1. Add Customer Modal */}
      {addCustomerOpen && (
        <AddCustomerModal
          isOpen={addCustomerOpen}
          onClose={() => setAddCustomerOpen(false)}
          onAddCustomer={onAddCustomer}
          cities={cities}
        />
      )}

      {/* 2. Edit Customer Modal */}
      {editingCustomer && (
        <EditCustomerModal
          isOpen={Boolean(editingCustomer)}
          onClose={() => setEditingCustomer(null)}
          customer={editingCustomer}
          onUpdateCustomer={onEditCustomer}
          cities={cities}
        />
      )}

      {/* 3. Customer Details & History Modal */}
      {viewingCustomer && (
        <CustomerDetailsModal
          isOpen={Boolean(viewingCustomer)}
          onClose={() => setViewingCustomer(null)}
          customer={viewingCustomer}
          orders={orders}
        />
      )}

      {/* 4. Delete Confirm Modal */}
      {deletingCustomer && (
        <DeleteConfirmModal
          isOpen={Boolean(deletingCustomer)}
          onClose={() => setDeletingCustomer(null)}
          onConfirm={() => onDeleteCustomer && onDeleteCustomer(deletingCustomer.id)}
          title={lang === 'mr' ? 'ग्राहक हटवा' : 'Delete Customer'}
          itemName={deletingCustomer.name}
          message={lang === 'mr'
            ? `"${deletingCustomer.name}" यांची माहिती कायमस्वरूपी हटवली जाईल. तुम्हाला खात्री आहे का?`
            : `Customer "${deletingCustomer.name}" will be permanently removed.`}
        />
      )}

    </div>
  );
}
