import { createClient } from "npm:@insforge/sdk";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, apikey",
};

type TtsProvider = "elevenlabs" | "cartesia";

interface TtsRequest {
  text: string;
  voiceId?: string; // Provider-specific voice ID
  provider?: TtsProvider; // Defaults to "elevenlabs" for back-compat
}

// Cartesia default voice — calm, clear English. Swap during testing.
// Default voice: Victoria — Refined Coordinator (British feminine).
// Crisp, professional British female suited to breath-cue guidance.
const CARTESIA_DEFAULT_VOICE_ID = "dc30854e-e398-4579-9dc8-16f6cb2c19b9";
const CARTESIA_VERSION = "2026-03-01";

export default async function (req: Request): Promise<Response> {
  if (req.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }

  try {
    // Authenticate user
    const authHeader = req.headers.get("Authorization");
    const userToken = authHeader ? authHeader.replace("Bearer ", "") : null;

    const client = createClient({
      baseUrl: Deno.env.get("INSFORGE_BASE_URL"),
      edgeFunctionToken: userToken,
    });

    const { data: userData } = await client.auth.getCurrentUser();
    if (!userData?.user?.id) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body: TtsRequest = await req.json();

    if (!body.text || typeof body.text !== "string" || body.text.length > 500) {
      return new Response(
        JSON.stringify({
          error: "Text is required and must be under 500 characters.",
        }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const provider: TtsProvider = body.provider ?? "elevenlabs";

    let ttsResponse: Response;
    let contentType: string;

    if (provider === "cartesia") {
      const CARTESIA_API_KEY = Deno.env.get("CARTESIA_API_KEY");
      if (!CARTESIA_API_KEY) {
        return new Response(
          JSON.stringify({ error: "Cartesia TTS not configured" }),
          {
            status: 503,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          }
        );
      }

      const voiceId = body.voiceId || CARTESIA_DEFAULT_VOICE_ID;

      ttsResponse = await fetch("https://api.cartesia.ai/tts/bytes", {
        method: "POST",
        headers: {
          "X-API-Key": CARTESIA_API_KEY,
          "Cartesia-Version": CARTESIA_VERSION,
          "Content-Type": "application/json",
          Accept: "audio/mpeg",
        },
        body: JSON.stringify({
          model_id: "sonic-3.5",
          transcript: body.text,
          voice: { mode: "id", id: voiceId },
          // MP3, not WAV: Cartesia's `/tts/bytes` streams a WAV whose
          // RIFF and `data` chunk-size fields stay at 0xFFFFFFFF.
          // Strict decoders (SoLoud on desktop, Windows SoundPlayer)
          // reject the file and produce silence. MP3 has no
          // length-in-header dependency, so the streamed bytes are
          // immediately playable end-to-end.
          output_format: {
            container: "mp3",
            sample_rate: 44100,
            bit_rate: 128000,
          },
          language: "en",
        }),
      });
      contentType = "audio/mpeg";
    } else {
      const ELEVENLABS_API_KEY = Deno.env.get("ELEVENLABS_API_KEY");
      if (!ELEVENLABS_API_KEY) {
        return new Response(
          JSON.stringify({ error: "ElevenLabs TTS not configured" }),
          {
            status: 503,
            headers: { ...corsHeaders, "Content-Type": "application/json" },
          }
        );
      }

      // Default voice: "Rachel" — calm, clear female voice suited for guidance
      const voiceId = body.voiceId || "21m00Tcm4TlvDq8ikWAM";

      ttsResponse = await fetch(
        `https://api.elevenlabs.io/v1/text-to-speech/${voiceId}`,
        {
          method: "POST",
          headers: {
            "xi-api-key": ELEVENLABS_API_KEY,
            "Content-Type": "application/json",
            Accept: "audio/mpeg",
          },
          body: JSON.stringify({
            text: body.text,
            model_id: "eleven_turbo_v2_5",
            voice_settings: {
              stability: 0.75,
              similarity_boost: 0.75,
              style: 0.3,
            },
          }),
        }
      );
      contentType = "audio/mpeg";
    }

    if (!ttsResponse.ok) {
      const errorText = await ttsResponse.text();
      return new Response(
        JSON.stringify({
          error: `TTS generation failed: ${ttsResponse.status}`,
          provider,
          detail: errorText,
        }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // Stream the audio bytes back to client
    const audioBytes = await ttsResponse.arrayBuffer();

    return new Response(audioBytes, {
      status: 200,
      headers: {
        ...corsHeaders,
        "Content-Type": contentType,
        "Content-Length": audioBytes.byteLength.toString(),
      },
    });
  } catch (error) {
    const message =
      error instanceof Error ? error.message : "Internal server error";
    return new Response(JSON.stringify({ error: message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
}
