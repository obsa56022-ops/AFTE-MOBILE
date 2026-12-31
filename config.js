/* Add your Supabase project values here. Never put a service_role key in frontend code. */
window.AFTE_CONFIG = { SUPABASE_URL: 'https://wlmwrcutxacsjcumdbqw.supabase.co', SUPABASE_ANON_KEY: 'sb_publishable_auQ_6SjAZWFCAfUwmryMFA_6hUrzRk5', WHATSAPP_NUMBER: '251937681302' };
window.db = null;
if (window.supabase && !window.AFTE_CONFIG.SUPABASE_URL.startsWith('YOUR_')) {
  window.db = window.supabase.createClient(window.AFTE_CONFIG.SUPABASE_URL, window.AFTE_CONFIG.SUPABASE_ANON_KEY);
}
window.money = n => 'ETB ' + Number(n || 0).toLocaleString('en-US', {maximumFractionDigits:2});
window.escapeHTML = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
window.whatsappLink = text => `https://wa.me/${window.AFTE_CONFIG.WHATSAPP_NUMBER}?text=${encodeURIComponent(text)}`;
