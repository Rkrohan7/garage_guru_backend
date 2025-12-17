import React from 'react';
import { Home, FileText, Package, BookOpen, User } from 'lucide-react';
import type { NavRoute } from '../types';

interface BottomNavProps {
    currentRoute: NavRoute;
    onNavigate: (route: NavRoute) => void;
}

const BottomNav: React.FC<BottomNavProps> = ({ currentRoute, onNavigate }) => {
    const navItems: { route: NavRoute; icon: React.ReactNode; label: string }[] = [
        { route: 'dashboard', icon: <Home size={24} />, label: 'Home' },
        { route: 'jobs', icon: <FileText size={24} />, label: 'Jobs' },
        { route: 'inventory', icon: <Package size={24} />, label: 'Stock' },
        { route: 'cashbook', icon: <BookOpen size={24} />, label: 'Cashbook' },
        { route: 'profile', icon: <User size={24} />, label: 'Profile' },
    ];

    
    return (
        <nav className="fixed bottom-0 left-0 right-0 bg-white border-t border-slate-200 safe-bottom z-30 no-print">
            <div className="flex justify-around items-center h-16">
                {navItems.map(({ route, icon, label }) => (
                    <button
                        key={route}
                        onClick={() => onNavigate(route)}
                        className={`flex flex-col items-center justify-center flex-1 h-full transition-colors touch-target ${currentRoute === route
                            ? 'text-indigo-600'
                            : 'text-slate-400 active:text-slate-600'
                            }`}
                    >
                        {icon}
                        <span className="text-xs mt-1">{label}</span>
                    </button>
                ))}
            </div>
        </nav>
    );
};

export default BottomNav;
