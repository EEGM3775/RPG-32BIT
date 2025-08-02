
import { GoogleGenAI } from "@google/genai";
import { NPC, Player, Region } from '../types';

if (!process.env.API_KEY) {
    console.warn("API_KEY environment variable not set. Using mock data for Gemini API.");
}

const ai = new GoogleGenAI({ apiKey: process.env.API_KEY || "mock_key" });

export const getDynamicNpcDialog = async (npc: NPC, player: Player, region: Region): Promise<string> => {
    // If API key is not provided, return the initial dialog.
    if (!process.env.API_KEY) {
        return new Promise(resolve => setTimeout(() => resolve(npc.initialDialog), 500));
    }
    
    const prompt = `
        You are an NPC in a 16-bit RPG game. Your name is ${npc.name} and you are ${npc.role}.
        You are speaking to a player named "Hero" who is level ${player.level}.
        The player is currently in a region called "${region.name}".
        The player has the following items in their inventory: ${player.inventory.join(', ') || 'nothing'}.
        
        The player has just approached you to talk.
        
        Please provide a short, in-character response (2-3 sentences max). Your response should be mysterious, helpful, or quirky, fitting a classic RPG. Do not break character.
    `;

    try {
        const response = await ai.models.generateContent({
            model: "gemini-2.5-flash",
            contents: prompt,
            config: {
                temperature: 0.9,
                topK: 50,
                topP: 0.95,
                // Disable thinking for faster, more conversational responses suitable for an NPC.
                thinkingConfig: { thinkingBudget: 0 }
            }
        });

        return response.text.trim();
    } catch (error) {
        console.error("Error fetching dynamic dialog from Gemini:", error);
        // Fallback to initial dialog on API error
        return npc.initialDialog;
    }
};
