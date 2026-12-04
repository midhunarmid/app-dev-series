package com.example.ordersfire.assistant

import com.google.firebase.Firebase
import com.google.firebase.ai.ai
import com.google.firebase.ai.type.GenerativeBackend
import com.google.firebase.ai.type.Schema
import com.google.firebase.ai.type.content
import com.google.firebase.ai.type.generationConfig
import org.json.JSONObject

/** Gemini through Firebase AI Logic: no API key in the app, App Check on every call. */
class GeminiAssistantModel(modelName: String) : AssistantModel {
    private val model = Firebase
        .ai(backend = GenerativeBackend.googleAI(), useLimitedUseAppCheckTokens = true)
        .generativeModel(
            modelName = modelName, // from Remote Config: switch models without a release
            systemInstruction = content { text(ASSISTANT_RULES) },
            generationConfig = generationConfig {
                responseMimeType = "application/json"
                responseSchema = Schema.obj(
                    properties = mapOf(
                        "answer" to Schema.string(),
                        "knownEta" to Schema.string(),
                        "needsSupport" to Schema.boolean(),
                    ),
                    optionalProperties = listOf("knownEta"),
                )
                temperature = 0.2f
                maxOutputTokens = 300
            },
        )

    override suspend fun ask(prompt: String): AssistantReply {
        val json = JSONObject(model.generateContent(prompt).text ?: "{}")
        return AssistantReply(
            answer = json.optString("answer"),
            knownEta = json.optString("knownEta").ifEmpty { null },
            needsSupport = json.optBoolean("needsSupport"),
        )
    }
}
