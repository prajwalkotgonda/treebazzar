import React, { useEffect, useRef, useState } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { MapPin, Search, Crosshair, Loader2, ExternalLink } from 'lucide-react';

const DEFAULT_LAT = 16.8524;
const DEFAULT_LNG = 74.5815;

const PIN_ICON = L.divIcon({
  className: 'tb-map-pin',
  html: `<div style="display:flex;align-items:center;justify-content:center;width:32px;height:32px;transform:translate(-50%,-100%);">
    <svg width="32" height="32" viewBox="0 0 24 24" fill="#1E5631" stroke="#ffffff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="filter:drop-shadow(0 3px 6px rgba(0,0,0,0.35));">
      <path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/>
      <circle cx="12" cy="10" r="3" fill="#ffffff"/>
    </svg>
  </div>`,
  iconSize: [0, 0],
  iconAnchor: [0, 0],
});

export default function LocationMapPicker({
  latitude,
  longitude,
  address,
  lang = 'en',
  onLocationChange,
  onAddressChange,
}) {
  const mapContainerRef = useRef(null);
  const mapRef = useRef(null);
  const markerRef = useRef(null);

  const [searchText, setSearchText] = useState('');
  const [isSearching, setIsSearching] = useState(false);
  const [isLocating, setIsLocating] = useState(false);
  const [isReverseGeocoding, setIsReverseGeocoding] = useState(false);
  const [mapError, setMapError] = useState('');

  const lat = Number.isFinite(Number(latitude)) ? Number(latitude) : DEFAULT_LAT;
  const lng = Number.isFinite(Number(longitude)) ? Number(longitude) : DEFAULT_LNG;

  const reverseGeocode = async (nextLat, nextLng) => {
    setIsReverseGeocoding(true);
    try {
      const res = await fetch(
        `https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${nextLat}&lon=${nextLng}&accept-language=en`,
        { headers: { Accept: 'application/json' } }
      );
      if (!res.ok) return;
      const data = await res.json();
      if (data?.display_name) {
        const addr = data.address || {};
        const detectedCity =
          addr.city || addr.town || addr.village || addr.county || addr.state_district || '';
        onLocationChange?.({
          latitude: Number(nextLat.toFixed(6)),
          longitude: Number(nextLng.toFixed(6)),
          address: data.display_name,
          detectedCity,
        });
      }
    } catch {
      // Non-fatal: coordinates are already updated
    } finally {
      setIsReverseGeocoding(false);
    }
  };

  const updatePoint = (nextLat, nextLng, shouldReverse = true) => {
    const fixedLat = Number(nextLat.toFixed(6));
    const fixedLng = Number(nextLng.toFixed(6));
    if (markerRef.current) {
      markerRef.current.setLatLng([fixedLat, fixedLng]);
    }
    if (mapRef.current) {
      mapRef.current.panTo([fixedLat, fixedLng]);
    }
    onLocationChange?.({ latitude: fixedLat, longitude: fixedLng });
    if (shouldReverse) {
      void reverseGeocode(fixedLat, fixedLng);
    }
  };

  useEffect(() => {
    if (!mapContainerRef.current || mapRef.current) return;

    const map = L.map(mapContainerRef.current, {
      center: [lat, lng],
      zoom: 13,
      zoomControl: true,
    });

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '&copy; OpenStreetMap',
      maxZoom: 19,
    }).addTo(map);

    const marker = L.marker([lat, lng], {
      draggable: true,
      icon: PIN_ICON,
    }).addTo(map);

    marker.on('dragend', () => {
      const pos = marker.getLatLng();
      updatePoint(pos.lat, pos.lng, true);
    });

    map.on('click', (e) => {
      updatePoint(e.latlng.lat, e.latlng.lng, true);
    });

    mapRef.current = map;
    markerRef.current = marker;

    const timer = setTimeout(() => {
      map.invalidateSize();
    }, 200);

    return () => {
      clearTimeout(timer);
      map.remove();
      mapRef.current = null;
      markerRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const handleSearch = async () => {
    const query = searchText.trim();
    if (!query) return;
    setIsSearching(true);
    setMapError('');
    try {
      const res = await fetch(
        `https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&countrycodes=in&q=${encodeURIComponent(query)}`,
        { headers: { Accept: 'application/json' } }
      );
      const results = await res.json();
      if (Array.isArray(results) && results.length > 0) {
        const hit = results[0];
        const nextLat = parseFloat(hit.lat);
        const nextLng = parseFloat(hit.lon);
        if (mapRef.current) {
          mapRef.current.setView([nextLat, nextLng], 15);
        }
        if (markerRef.current) {
          markerRef.current.setLatLng([nextLat, nextLng]);
        }
        onLocationChange?.({
          latitude: Number(nextLat.toFixed(6)),
          longitude: Number(nextLng.toFixed(6)),
          address: hit.display_name || address,
        });
      } else {
        setMapError(lang === 'mr' ? 'ठिकाण सापडले नाही. मॅपवर क्लिक करून पिन करा.' : 'Place not found. Click directly on the map to pin.');
      }
    } catch {
      setMapError(lang === 'mr' ? 'लोकेशन शोधता आले नाही.' : 'Could not search location.');
    } finally {
      setIsSearching(false);
    }
  };

  const handleUseCurrentLocation = () => {
    if (!navigator.geolocation) {
      setMapError(lang === 'mr' ? 'ब्राउझरमध्ये GPS लोकेशन उपलब्ध नाही.' : 'Geolocation is not supported by your browser.');
      return;
    }
    setIsLocating(true);
    setMapError('');
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        setIsLocating(false);
        const nextLat = pos.coords.latitude;
        const nextLng = pos.coords.longitude;
        if (mapRef.current) {
          mapRef.current.setView([nextLat, nextLng], 16);
        }
        updatePoint(nextLat, nextLng, true);
      },
      () => {
        setIsLocating(false);
        setMapError(lang === 'mr' ? 'लोकेशन परवानगी नाकारली किंवा GPS बंद आहे.' : 'Location permission denied or unavailable.');
      },
      { enableHighAccuracy: true, timeout: 10000 }
    );
  };

  return (
    <div className="p-3.5 rounded-2xl bg-slate-50 border border-slate-200/90 space-y-2.5">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex items-center gap-1.5">
          <MapPin className="w-3.5 h-3.5 text-[#1E5631]" />
          <span className="text-xs font-extrabold uppercase tracking-wider text-slate-800">
            {lang === 'mr' ? 'मॅपवरून अचूक पिन लोकेशन निवडा' : 'Pinpoint Nursery Location on Map'}
          </span>
        </div>

        <button
          type="button"
          onClick={handleUseCurrentLocation}
          disabled={isLocating}
          className="px-2.5 py-1 rounded-lg bg-emerald-50 hover:bg-emerald-100 text-[#1E5631] border border-emerald-200 text-[11px] font-bold flex items-center gap-1 cursor-pointer disabled:opacity-60"
        >
          {isLocating ? <Loader2 className="w-3 h-3 animate-spin" /> : <Crosshair className="w-3 h-3" />}
          <span>{lang === 'mr' ? 'माझे सध्याचे लोकेशन' : 'Use Current GPS'}</span>
        </button>
      </div>

      {/* Search Bar */}
      <div className="flex items-center gap-2">
        <div className="relative flex-1">
          <Search className="w-3.5 h-3.5 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            value={searchText}
            onChange={(e) => setSearchText(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter') {
                e.preventDefault();
                void handleSearch();
              }
            }}
            placeholder={lang === 'mr' ? 'गाव, शहर किंवा पत्ता शोधा (उदा. सांगली, मिरज)...' : 'Search village, city or landmark (e.g. Kupwad, Sangli)...'}
            className="w-full text-xs pl-8 pr-3 py-2 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
          />
        </div>
        <button
          type="button"
          onClick={() => void handleSearch()}
          disabled={isSearching || !searchText.trim()}
          className="px-3 py-2 rounded-xl bg-[#1E5631] hover:bg-[#184729] text-white text-xs font-bold flex items-center gap-1 disabled:opacity-50 cursor-pointer shrink-0"
        >
          {isSearching ? <Loader2 className="w-3.5 h-3.5 animate-spin" /> : <Search className="w-3.5 h-3.5" />}
          <span>{lang === 'mr' ? 'शोधा' : 'Find'}</span>
        </button>
      </div>

      {/* Interactive Map */}
      <div className="relative rounded-xl overflow-hidden border border-slate-200 bg-slate-100">
        <div ref={mapContainerRef} className="w-full h-48 z-0" />
        <div className="absolute bottom-2 left-2 z-[400] bg-white/95 backdrop-blur-xs px-2.5 py-1 rounded-lg border border-slate-200 shadow-xs text-[10px] font-semibold text-slate-700 flex items-center gap-1.5">
          {isReverseGeocoding ? (
            <>
              <Loader2 className="w-3 h-3 animate-spin text-[#1E5631]" />
              <span>{lang === 'mr' ? 'पत्ता शोधत आहे...' : 'Fetching address...'}</span>
            </>
          ) : (
            <span>
              📍 {lat.toFixed(5)}, {lng.toFixed(5)}
            </span>
          )}
        </div>
        <a
          href={`https://maps.google.com/?q=${lat},${lng}`}
          target="_blank"
          rel="noreferrer"
          className="absolute bottom-2 right-2 z-[400] bg-white/95 hover:bg-white px-2 py-1 rounded-lg border border-slate-200 shadow-xs text-[10px] font-bold text-[#1E5631] flex items-center gap-1"
        >
          <span>Google Maps</span>
          <ExternalLink className="w-2.5 h-2.5" />
        </a>
      </div>

      {mapError && <p className="text-[11px] text-rose-600 font-medium">{mapError}</p>}

      {/* Pinned Address (Editable) */}
      <div>
        <label className="block text-[11px] font-bold uppercase tracking-wider text-slate-600 mb-1">
          {lang === 'mr' ? 'पिन केलेला पत्ता (मॅपवर क्लिक करून किंवा ड्रॅग करून बदला)' : 'Pinned Address (click or drag pin on map)'}
        </label>
        <input
          type="text"
          value={address}
          onChange={(e) => onAddressChange?.(e.target.value)}
          placeholder={lang === 'mr' ? 'मॅपवर पिन केल्यावर पत्ता आपोआप येईल किंवा येथे टाइप करा' : 'Click on map to auto-fill address or type here'}
          className="w-full text-xs p-2.5 rounded-xl border border-slate-200 bg-white focus:outline-none focus:ring-2 focus:ring-[#2E7D32]"
        />
      </div>
    </div>
  );
}
