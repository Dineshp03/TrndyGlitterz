/**
 * ImgBB Image Upload Helper
 * Unlimited free image hosting & bandwidth
 */
export async function uploadToImgbb(buffer: Buffer, filename?: string): Promise<string> {
  const apiKey = process.env.IMGBB_API_KEY;
  if (!apiKey) {
    throw new Error("IMGBB_API_KEY is not set in environment variables");
  }

  const formData = new FormData();
  const blob = new Blob([new Uint8Array(buffer)]);
  formData.append("image", blob, filename || "product.jpg");

  const response = await fetch(`https://api.imgbb.com/1/upload?key=${apiKey}`, {
    method: "POST",
    body: formData,
  });

  const data = await response.json();
  if (!response.ok || !data.success) {
    throw new Error(data?.error?.message || `ImgBB upload failed: ${response.statusText}`);
  }

  // data.data.url is direct link (e.g. https://i.ibb.co/..../product.jpg)
  return data.data.url;
}

