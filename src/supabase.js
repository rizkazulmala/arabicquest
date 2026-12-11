// Supabase client. Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY in the environment.
import { createClient } from '@supabase/supabase-js';
const url = import.meta.env.VITE_SUPABASE_URL;
const key = import.meta.env.VITE_SUPABASE_ANON_KEY;
export const hasSupabaseConfig = Boolean(url && key);
export const supabase = hasSupabaseConfig ? createClient(url, key, { auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true} }) : null;
