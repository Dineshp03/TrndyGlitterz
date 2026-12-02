import { NextRequest, NextResponse } from "next/server";
import { uploadToImgbb } from "@/lib/imgbb";
import { createClient } from "@supabase/supabase-js";

export async function POST(request: NextRequest) {
  try {
    const formData = await request.formData();
    const file = formData.get("file") as File | null;

    if (!file) {
      return NextResponse.json({ error: "No file provided" }, { status: 400 });
    }

    // Validate file type
    if (!file.type.startsWith("image/")) {
      return NextResponse.json({ error: "File must be an image" }, { status: 400 });
    }

    // 10 MB server-side guard
    if (file.size > 10 * 1024 * 1024) {
      return NextResponse.json(
        { error: "File too large (max 10 MB). Please compress before uploading." },
        { status: 400 }
      );
    }

    // Derive a clean extension
    const ext = (file.name.split(".").pop() ?? "jpg").toLowerCase().replace(/[^a-z0-9]/g, "");
    const safeExt = ["jpg", "jpeg", "png", "webp", "gif", "avif"].includes(ext) ? ext : "jpg";
    const filename = `product-${Date.now()}-${Math.random().toString(36).slice(2, 8)}.${safeExt}`;

    const arrayBuffer = await file.arrayBuffer();
    const buffer = Buffer.from(arrayBuffer);

    // 1. Prefer ImgBB (Unlimited Free Bandwidth & Storage)
    if (process.env.IMGBB_API_KEY) {
      try {
        const publicUrl = await uploadToImgbb(buffer, filename);
        return NextResponse.json({ url: publicUrl }, { status: 200 });
      } catch (imgbbErr) {
        console.error("ImgBB upload failed, attempting fallback:", imgbbErr);
      }
    }

    // 2. Fallback: Supabase Storage
    const supabaseAdmin = createClient(
      (process.env.NEXT_PUBLIC_SUPABASE_URL && process.env.NEXT_PUBLIC_SUPABASE_URL !== "undefined" ? process.env.NEXT_PUBLIC_SUPABASE_URL : "https://placeholder.supabase.co").trim(),
      (process.env.SUPABASE_SERVICE_ROLE_KEY || "placeholder").trim()
    );

    const { data, error } = await supabaseAdmin.storage
      .from("product-images")
      .upload(`products/${filename}`, buffer, {
        contentType: file.type,
        upsert: false,
      });

    if (error) {
      console.error("Supabase storage upload error:", error);
      return NextResponse.json(
        { error: error.message || "Upload failed" },
        { status: 500 }
      );
    }

    const { data: urlData } = supabaseAdmin.storage
      .from("product-images")
      .getPublicUrl(data.path);

    return NextResponse.json({ url: urlData.publicUrl }, { status: 200 });
  } catch (err) {
    const e = err as Error;
    console.error("Upload route error:", e);
    return NextResponse.json(
      { error: e.message || "Internal server error" },
      { status: 500 }
    );
  }
}
