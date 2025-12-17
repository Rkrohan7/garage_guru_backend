// Job Status Lifecycle: Estimate → Open → Completed → Closed
export type JobStatus = 'Estimate' | 'Open' | 'Completed' | 'Closed';

// Item Types: Spare, Lube, Labor
export type ItemType = 'Spare' | 'Lube' | 'Labor';

// Inventory Item
export interface InventoryItem {
    id: string;
    type: ItemType;
    name: string;
    partNo?: string;
    manufacturer?: string;
    stock: number; // Services have infinite stock (-1)
    buyPrice: number;
    sellPrice: number;
    minStock: number;
}

// Job Item (Item added to a job card)
export interface JobItem {
    id: string;
    inventoryItemId: string;
    name: string;
    type: ItemType;
    partNo?: string;
    quantity: number;
    unitPrice: number;
    total: number;
}

// Customer Details
export interface Customer {
    name: string;
    phone: string;
    address?: string;
}

// Vehicle Details
export interface Vehicle {
    plateNumber: string;
    make: string;
    model: string;
    kmReading: number;
    fuelLevel?: string;
}

// Job Card
export interface Job {
    id: string;
    jobNumber: string;
    status: JobStatus;
    isQuickBill: boolean;
    customer: Customer;
    vehicle: Vehicle;
    complaintNotes?: string;
    items: JobItem[];
    subtotal: number;
    discount: number;
    total: number;
    paid: boolean;
    paymentDate?: string;
    createdAt: string;
    updatedAt: string;
    assignedMechanic?: string;
}

// Cashbook Entry
export type CashbookEntryType = 'Credit' | 'Debit';

export interface CashbookEntry {
    id: string;
    type: CashbookEntryType;
    amount: number;
    category: string;
    description?: string;
    linkedJobId?: string;
    date: string;
    createdAt: string;
}

// Garage Profile
export interface GarageProfile {
    shopName: string;
    address: string;
    contact: string;
    email?: string;
    logoUrl?: string;
    termsAndConditions?: string;
    gstNumber?: string;
}

// Mechanic
export interface Mechanic {
    id: string;
    name: string;
    phone?: string;
    specialty?: string;
}

// App State
export interface AppState {
    jobs: Job[];
    inventory: InventoryItem[];
    cashbook: CashbookEntry[];
    profile: GarageProfile;
    mechanics: Mechanic[];
    lastBackup?: string;
}

// AI Suggestion Response
export interface AISuggestion {
    items: {
        name: string;
        type: ItemType;
        estimatedQuantity?: number;
        notes?: string;
    }[];
}

// Navigation
export type NavRoute = 'dashboard' | 'jobs' | 'inventory' | 'cashbook' | 'profile';
