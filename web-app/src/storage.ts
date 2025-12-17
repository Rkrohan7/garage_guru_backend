import { AppState, GarageProfile } from './types';

const STORAGE_KEY = 'garage_guru_data';
const BACKUP_KEY = 'garage_guru_backup';

/**
 * Default initial state
 */
const defaultState: AppState = {
    jobs: [],
    inventory: [
        // Sample data for demonstration
        {
            id: 'inv-1',
            type: 'Labor',
            name: 'Engine Oil Change',
            stock: -1, // Infinite stock for services
            buyPrice: 0,
            sellPrice: 500,
            minStock: 0,
        },
        {
            id: 'inv-2',
            type: 'Labor',
            name: 'Brake Pad Replacement',
            stock: -1,
            buyPrice: 0,
            sellPrice: 800,
            minStock: 0,
        },
        {
            id: 'inv-3',
            type: 'Labor',
            name: 'General Service',
            stock: -1,
            buyPrice: 0,
            sellPrice: 1200,
            minStock: 0,
        },
        {
            id: 'inv-4',
            type: 'Spare',
            name: 'Air Filter',
            partNo: 'AF-001',
            manufacturer: 'Bosch',
            stock: 15,
            buyPrice: 250,
            sellPrice: 400,
            minStock: 5,
        },
        {
            id: 'inv-5',
            type: 'Spare',
            name: 'Brake Pad Set',
            partNo: 'BP-002',
            manufacturer: 'TVS',
            stock: 8,
            buyPrice: 600,
            sellPrice: 900,
            minStock: 3,
        },
        {
            id: 'inv-6',
            type: 'Lube',
            name: 'Engine Oil 5W-30 (1L)',
            partNo: 'EO-5W30',
            manufacturer: 'Castrol',
            stock: 20,
            buyPrice: 350,
            sellPrice: 550,
            minStock: 10,
        },
        {
            id: 'inv-7',
            type: 'Lube',
            name: 'Gear Oil (500ml)',
            partNo: 'GO-500',
            manufacturer: 'Shell',
            stock: 12,
            buyPrice: 200,
            sellPrice: 320,
            minStock: 5,
        },
    ],
    cashbook: [],
    profile: {
        shopName: 'Garage Guru',
        address: '123 Main Street, Mumbai, Maharashtra 400001',
        contact: '+91 98765 43210',
        email: 'info@garageguru.com',
        logoUrl: '',
        termsAndConditions: '1. Payment due upon completion of work.\n2. We are not responsible for items left in the vehicle.\n3. All warranties are subject to manufacturer terms.',
        gstNumber: '',
    },
    mechanics: [
        {
            id: 'mech-1',
            name: 'Ramesh Kumar',
            phone: '+91 98765 11111',
            specialty: 'Engine',
        },
        {
            id: 'mech-2',
            name: 'Suresh Yadav',
            phone: '+91 98765 22222',
            specialty: 'Electrical',
        },
    ],
};

/**
 * Load state from localStorage
 */
export const loadState = (): AppState => {
    try {
        const serialized = localStorage.getItem(STORAGE_KEY);
        if (serialized === null) {
            return defaultState;
        }
        const loaded = JSON.parse(serialized);

        // Merge with default state to handle new fields
        return {
            ...defaultState,
            ...loaded,
            profile: { ...defaultState.profile, ...loaded.profile },
        };
    } catch (err) {
        console.error('Failed to load state:', err);
        return defaultState;
    }
};

/**
 * Save state to localStorage
 */
export const saveState = (state: AppState): void => {
    try {
        const serialized = JSON.stringify(state);
        localStorage.setItem(STORAGE_KEY, serialized);
    } catch (err) {
        console.error('Failed to save state:', err);
    }
};

/**
 * Create backup
 */
export const createBackup = (): void => {
    try {
        const state = loadState();
        const backup = {
            ...state,
            lastBackup: new Date().toISOString(),
        };
        const serialized = JSON.stringify(backup);
        localStorage.setItem(BACKUP_KEY, serialized);
    } catch (err) {
        console.error('Failed to create backup:', err);
    }
};

/**
 * Restore from backup
 */
export const restoreBackup = (): AppState | null => {
    try {
        const serialized = localStorage.getItem(BACKUP_KEY);
        if (serialized === null) {
            return null;
        }
        return JSON.parse(serialized);
    } catch (err) {
        console.error('Failed to restore backup:', err);
        return null;
    }
};

/**
 * Clear all data (factory reset)
 */
export const clearAllData = (): void => {
    try {
        localStorage.removeItem(STORAGE_KEY);
        localStorage.removeItem(BACKUP_KEY);
    } catch (err) {
        console.error('Failed to clear data:', err);
    }
};

/**
 * Auto-backup (call this periodically)
 */
export const autoBackup = (): void => {
    const state = loadState();
    const lastBackupDate = state.lastBackup ? new Date(state.lastBackup) : null;
    const now = new Date();

    // Backup once per day
    if (!lastBackupDate || (now.getTime() - lastBackupDate.getTime()) > 24 * 60 * 60 * 1000) {
        createBackup();
    }
};
