import { S3Client, PutObjectCommand } from "@aws-sdk/client-s3";

const accountId = process.env.R2_ACCOUNT_ID || "06d1f7549bb2f232b2beacf1ae62d175";
const accessKeyId = process.env.R2_ACCESS_KEY_ID;
const secretAccessKey = process.env.R2_SECRET_ACCESS_KEY;
const bucketName = process.env.R2_BUCKET_NAME || "trendyglitterz-images";
const publicUrl = process.env.NEXT_PUBLIC_R2_PUBLIC_URL;

let _s3Client: S3Client | null = null;

export function getR2Client(): S3Client {
  if (_s3Client) return _s3Client;

  if (!accessKeyId || !secretAccessKey) {
    throw new Error("R2 credentials missing. Ensure R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY are set in .env.local");
  }

  _s3Client = new S3Client({
    region: "auto",
    endpoint: `https://${accountId}.r2.cloudflarestorage.com`,
    credentials: {
      accessKeyId,
      secretAccessKey,
    },
  });

  return _s3Client;
}

export async function uploadToR2({
  buffer,
  filename,
  contentType,
}: {
  buffer: Buffer;
  filename: string;
  contentType: string;
}): Promise<string> {
  const client = getR2Client();

  await client.send(
    new PutObjectCommand({
      Bucket: bucketName,
      Key: filename,
      Body: buffer,
      ContentType: contentType,
    })
  );

  const cleanBase = (publicUrl || "").replace(/\/+$/, "");
  return `${cleanBase}/${filename}`;
}

