import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

// ترويسة الـ CORS للسماح بالطلبات الخارجية عند الحاجة
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // التعامل مع طلبات الـ OPTIONS الخاصة بـ CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // 1. تهيئة اتصال Supabase باستخدام صلاحيات الـ Service Role لتخطي الـ RLS وتحديث كل السجلات
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    const { action } = await req.json().catch(() => ({ action: 'scan_all_targets' }))

    if (action === 'scan_all_targets') {
      // 2. جلب جميع العناوين المراقبة من قاعدة البيانات
      const { data: targets, error: fetchError } = await supabaseClient
        .from('monitored_targets')
        .select('id, target_address')

      if (fetchError) throw fetchError

      if (!targets || targets.length === 0) {
        return new Response(JSON.stringify({ message: "No targets to scan." }), {
          headers: { ...corsHeaders, "Content-Type": "application/json" },
          status: 200,
        })
      }

      console.log(`🚀 Starting background scan for ${targets.length} targets...`)

      // القوائم السوداء الشهيرة التي سنقوم بالفحص من خلالها (DNSBL)
      const dnsblLists = [
        'zen.spamhaus.org',
        'bl.spamcop.net',
        'dnsbl.sorbs.net'
      ]

      // 3. الدوران على كل العناوين وفحصها
      for (const target of targets) {
        const ip = target.target_address
        let isBlocked = false

        // التحقق من صحة الـ IP وهيكلته لعمل عكس له (مثال: 1.2.3.4 يصبح 4.3.2.1)
        const ipParts = ip.split('.')
        if (ipParts.length === 4) {
          const reversedIp = ipParts.reverse().join('.')
          
          // فحص الـ IP عبر الـ DNSBLs المحددة
          for (const blacklist of dnsblLists) {
            const queryHost = `${reversedIp}.${blacklist}`
            try {
              // نقوم بطلب حل الـ DNS (Deno.resolveDns) لمعرفة إن كان الـ IP مدرجاً
              const records = await Deno.resolveDns(queryHost, "A")
              if (records && records.length > 0) {
                isBlocked = true; // إذا تم إرجاع نتيجة، فهذا يعني أنه مدرج (محظور)
                break;
              }
            } catch (dnsError) {
              // إذا رمى خطأ NotFound (NXDOMAIN)، فهذا يعني أن العنوان سليم ونظيف في هذه القائمة
              if (dnsError.name !== "NotFound") {
                console.error(`Error resolving ${queryHost}:`, dnsError)
              }
            }
          }
        }

        // 4. تحديث حالة الهدف في قاعدة البيانات بشكل فوري
        await supabaseClient
          .from('monitored_targets')
          .update({
            is_blocked: isBlocked,
            last_checked_at: new Date().toISOString()
          })
          .eq('id', target.id)

        console.log(`🎯 Checked ${ip}: ${isBlocked ? 'BLOCKED 🚨' : 'CLEAN ✅'}`)
      }

      return new Response(JSON.stringify({ success: true, message: `Successfully scanned ${targets.length} targets.` }), {
        headers: { ...corsHeaders, "Content-Type": "application/json" },
        status: 200,
      })
    }

    return new Response(JSON.stringify({ error: "Invalid Action" }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 400,
    })

  } catch (err) {
    console.error("Fatal function error:", err)
    return new Response(JSON.stringify({ error: err.message }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 500,
    })
  }
})