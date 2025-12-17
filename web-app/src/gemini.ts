import { GoogleGenerativeAI } from '@google/generative-ai';
import { AISuggestion, ItemType } from './types';

const API_KEY = import.meta.env.VITE_GEMINI_API_KEY || '';

let genAI: GoogleGenerativeAI | null = null;

/**
 * Initialize Gemini AI
 */
const initializeAI = () => {
    if (!API_KEY) {
        console.warn('Gemini API key not configured');
        return null;
    }
    if (!genAI) {
        genAI = new GoogleGenerativeAI(API_KEY);
    }
    return genAI;
};

/**
 * Get AI suggestions for repairs based on vehicle model and complaint
 */
export const getRepairSuggestions = async (
    vehicleModel: string,
    complaintNotes: string,
    vehicleType: '2-wheeler' | '4-wheeler' = '2-wheeler'
): Promise<AISuggestion> => {
    const ai = initializeAI();

    if (!ai) {
        throw new Error('Gemini API key not configured. Please add VITE_GEMINI_API_KEY to your .env file');
    }

    try {
        const model = ai.getGenerativeModel({ model: 'gemini-pro' });

        const prompt = `You are an expert automotive mechanic specializing in ${vehicleType} repair and maintenance.

Vehicle: ${vehicleModel}
Customer Complaint: ${complaintNotes}

Based on the complaint, suggest a list of repair items needed. For each item, specify:
- name: The service/part name
- type: Either "Labor" (for services like oil change, brake service), "Spare" (for replacement parts like air filter, brake pads), or "Lube" (for lubricants like engine oil, gear oil)
- estimatedQuantity: Typical quantity needed (use 1 for most items, but adjust for consumables)
- notes: Brief technical note or reason for including this item

Return ONLY a valid JSON object in this exact format, with no additional text:
{
  "items": [
    {
      "name": "string",
      "type": "Labor" | "Spare" | "Lube",
      "estimatedQuantity": number,
      "notes": "string"
    }
  ]
}

Be practical and suggest only necessary items based on the complaint. Limit to 5-8 most relevant items.`;

        const result = await model.generateContent(prompt);
        const response = await result.response;
        const text = response.text();

        // Try to extract JSON from response
        let jsonText = text.trim();

        // Remove markdown code blocks if present
        if (jsonText.startsWith('```json')) {
            jsonText = jsonText.replace(/```json\n?/g, '').replace(/```\n?/g, '');
        } else if (jsonText.startsWith('```')) {
            jsonText = jsonText.replace(/```\n?/g, '');
        }

        const parsed = JSON.parse(jsonText);

        // Validate the response structure
        if (!parsed.items || !Array.isArray(parsed.items)) {
            throw new Error('Invalid response format from AI');
        }

        // Validate each item
        parsed.items = parsed.items.filter((item: any) => {
            return item.name &&
                ['Labor', 'Spare', 'Lube'].includes(item.type) &&
                typeof item.estimatedQuantity === 'number';
        });

        return parsed as AISuggestion;
    } catch (error) {
        console.error('AI suggestion error:', error);
        throw new Error('Failed to get AI suggestions. Please try again or enter items manually.');
    }
};

/**
 * Check if AI is configured
 */
export const isAIConfigured = (): boolean => {
    return !!API_KEY;
};
