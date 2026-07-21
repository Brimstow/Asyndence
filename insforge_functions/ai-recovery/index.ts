import { createClient } from "npm:@insforge/sdk";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, apikey",
};

interface RecoveryRequest {
  avgRmssd: number;
  hrvTrend: number; // -1 to +1
  sessionDurationMinutes: number;
  hour: number; // 0-23
  sessionCount: number; // today's completed sessions
}

interface RecoveryResponse {
  type: "fullBreathing" | "shortBreathwork" | "microReset";
  title: string;
  description: string;
  durationSeconds: number;
  breathingPattern:
    | "boxBreathing"
    | "breathing478"
    | "resonanceBreathing"
    | null;
  breathingCycles: number | null;
  adaptiveBreakMultiplier: number; // 1.0 = no change, 1.5 = extend 50%, 0.75 = shorten
}

const SYSTEM_PROMPT = `You are a recovery science advisor for an ultradian focus timer app called Asyndence. Your job is to analyze a user's biometric data and session context to recommend the optimal recovery protocol for their break period.

You must respond with ONLY a valid JSON object (no markdown, no explanation) matching this exact schema:
{
  "type": "fullBreathing" | "shortBreathwork" | "microReset",
  "title": "<short title, max 30 chars>",
  "description": "<1-2 sentence personalized description explaining why this protocol>",
  "durationSeconds": <integer>,
  "breathingPattern": "boxBreathing" | "breathing478" | "resonanceBreathing" | null,
  "breathingCycles": <integer or null>,
  "adaptiveBreakMultiplier": <float, 0.5 to 2.0>
}

Recovery science rules:
- RMSSD (Root Mean Square of Successive Differences) measures parasympathetic nervous system activity. Higher = more recovered.
- Normal RMSSD ranges: 20-100ms for adults. Below 20ms indicates significant stress/fatigue.
- HRV trend: negative means declining (autonomic fatigue), positive means recovering, near-zero means stable.

Protocol selection guidelines:
- Declining HRV (trend < -0.2): fullBreathing with 4-7-8 pattern, extend break (multiplier 1.3-1.5)
- Moderately declining (-0.2 to -0.05): shortBreathwork with resonance, slight extension (1.1-1.3)
- Stable HRV (-0.05 to +0.05): shortBreathwork with resonance or box, normal break (0.9-1.1)
- Improving HRV (+0.05 to +0.2): microReset or short resonance, normal break (0.8-1.0)
- Strongly improving (> +0.2): microReset, can shorten break (0.7-0.9)

Time-of-day adjustments:
- Morning (5-11): favor resonance breathing for activation
- Afternoon (12-16): favor box breathing for sustained focus
- Evening (17-21): favor 4-7-8 for wind-down
- Late night (22-4): always favor 4-7-8, extend break

Session count adjustments:
- First session (count=0): lighter recovery
- 4+ sessions: shorter recovery to avoid fatigue from over-breathing
- 6+ sessions: micro-reset only, suggest stopping soon in description

Duration ranges by type:
- fullBreathing: 240-420 seconds (4-7 min)
- shortBreathwork: 90-240 seconds (1.5-4 min)
- microReset: 30-60 seconds

Breathing cycles by pattern:
- boxBreathing: cycle = 16s (4-4-4-4), so cycles = durationSeconds / 16
- breathing478: cycle = 19s (4-7-8), so cycles = durationSeconds / 19
- resonanceBreathing: cycle = 10s (5-5), so cycles = durationSeconds / 10`;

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
    const authHeader = req.headers.get("Authorization");
    const userToken = authHeader ? authHeader.replace("Bearer ", "") : null;

    const client = createClient({
      baseUrl: Deno.env.get("INSFORGE_BASE_URL"),
      edgeFunctionToken: userToken,
    });

    // Validate authenticated user
    const { data: userData } = await client.auth.getCurrentUser();
    if (!userData?.user?.id) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const body: RecoveryRequest = await req.json();

    // Validate input
    if (
      typeof body.avgRmssd !== "number" ||
      typeof body.hrvTrend !== "number" ||
      typeof body.sessionDurationMinutes !== "number" ||
      typeof body.hour !== "number" ||
      typeof body.sessionCount !== "number"
    ) {
      return new Response(
        JSON.stringify({ error: "Invalid request body. All fields required." }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    const userPrompt = `Analyze this biometric data and recommend a recovery protocol:

- Average RMSSD: ${body.avgRmssd.toFixed(1)} ms
- HRV Trend: ${body.hrvTrend.toFixed(3)} (${body.hrvTrend < -0.1 ? "declining" : body.hrvTrend > 0.1 ? "improving" : "stable"})
- Session Duration: ${body.sessionDurationMinutes} minutes
- Current Hour: ${body.hour}:00 (${body.hour >= 5 && body.hour < 12 ? "morning" : body.hour >= 12 && body.hour < 17 ? "afternoon" : body.hour >= 17 && body.hour < 22 ? "evening" : "late night"})
- Sessions Today: ${body.sessionCount}

Respond with ONLY the JSON object.`;

    const completion = await client.ai.chat.completions.create({
      model: "deepseek/deepseek-v3.2",
      messages: [
        { role: "system", content: SYSTEM_PROMPT },
        { role: "user", content: userPrompt },
      ],
      temperature: 0.3,
      maxTokens: 500,
    });

    const content = completion.choices[0]?.message?.content ?? "";

    // Parse the JSON response, stripping any markdown fences
    const jsonStr = content.replace(/```json?\n?/g, "").replace(/```/g, "").trim();
    const recovery: RecoveryResponse = JSON.parse(jsonStr);

    // Validate and clamp the response
    const validTypes = ["fullBreathing", "shortBreathwork", "microReset"];
    if (!validTypes.includes(recovery.type)) {
      recovery.type = "shortBreathwork";
    }

    const validPatterns = [
      "boxBreathing",
      "breathing478",
      "resonanceBreathing",
      null,
    ];
    if (!validPatterns.includes(recovery.breathingPattern)) {
      recovery.breathingPattern = null;
    }

    recovery.adaptiveBreakMultiplier = Math.max(
      0.5,
      Math.min(2.0, recovery.adaptiveBreakMultiplier ?? 1.0)
    );
    recovery.durationSeconds = Math.max(
      30,
      Math.min(420, recovery.durationSeconds)
    );

    if (recovery.breathingCycles !== null) {
      recovery.breathingCycles = Math.max(
        1,
        Math.min(30, recovery.breathingCycles!)
      );
    }

    return new Response(JSON.stringify(recovery), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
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
