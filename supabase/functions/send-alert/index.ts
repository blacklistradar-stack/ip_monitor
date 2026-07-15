import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.39.0"

const SUPABASE_URL = Deno.env.get("SUPABASE_URL");
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

serve(async (req: Request) => {
  try {
    console.log("🚀 بدء عملية فحص العناوين المجدولة...");
    
    const supabase = createClient(SUPABASE_URL!, SUPABASE_SERVICE_ROLE_KEY!);

    // 1. جلب جميع الأهداف المسجلة في قاعدة البيانات
    const { data: targets, error: fetchError } = await supabase
      .from("monitored_targets")
      .select("*");

    if (fetchError) throw fetchError;
    if (!targets || targets.length === 0) {
      return new Response(JSON.stringify({ message: "لا توجد عناوين لمراقبتها حالياً." }), { status: 200 });
    }

    console.log(`🔎 تم العثور على ${targets.length} هدف لفحصه.`);

    for (const target of targets) {
      const ip = target.target_address;
      let isBlockedNow = false;

      // 2. محاكاة أو فحص الـ IP الفعلي عبر DNSBL (أو API خارجي)
      // في البيئة الحقيقية نقوم بعمل عكس لترتيب الـ IP وفحصه عبر DNS:
      // مثال لـ IP: 1.2.3.4 نفحص 4.3.2.1.zen.spamhaus.org
      try {
        const ipParts = ip.split('.').reverse().join('.');
        const dnsBL = `${ipParts}.zen.spamhaus.org`;
        
        // استخدام DNS resolver الخاص بـ Deno للفحص السريع والمجاني
        const addresses = await Deno.resolveDns(dnsBL, "A");
        if (addresses && addresses.length > 0) {
          isBlockedNow = true; // إذا أرجع الـ DNS أي نتيجة، فهذا يعني أن الـ IP محظور!
          console.log(`🚨 الـ IP: ${ip} محظور على Spamhaus!`);
        }
      } catch (dnsError) {
        // إذا أرجع الـ DNS خطأ (مثل Host not found) فهذا يعني غالباً أن الـ IP سليم وغير محظور
        isBlockedNow = false;
        console.log(`✅ الـ IP: ${ip} يبدو سليماً.`);
      }

      // لتجربة السيناريو يدوياً بسهولة: إذا كان الـ IP هو '127.0.0.2'، سنعتبره محظوراً دائماً للتجربة
      if (ip === "127.0.0.2") {
        isBlockedNow = true;
      }

      // 3. إذا تغيرت الحالة، نقوم بتحديث قاعدة البيانات فوراً
      if (isBlockedNow !== target.is_blocked) {
        console.log(`🔄 تحديث حالة ${ip} في قاعدة البيانات من ${target.is_blocked} إلى ${isBlockedNow}`);
        
        const { error: updateError } = await supabase
          .from("monitored_targets")
          .update({ is_blocked: isBlockedNow, updated_at: new Date().toISOString() })
          .eq("id", target.id);

        if (updateError) {
          console.error(`❌ فشل تحديث الهدف ${ip}:`, updateError.message);
        }
      }
    }

    return new Response(JSON.stringify({ success: true, message: "اكتملت عملية الفحص بنجاح!" }), {
      headers: { "Content-Type": "application/json" },
      status: 200,
    });

  } catch (error) {
    const errMessage = error instanceof Error ? error.message : "خطأ غير معروف";
    console.error("❌ حدث خطأ أثناء الفحص المجدول:", errMessage);
    return new Response(JSON.stringify({ error: errMessage }), { status: 500 });
  }
});