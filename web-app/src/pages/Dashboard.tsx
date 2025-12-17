import React from 'react';
import { Plus, Zap, ShoppingBag, BookOpen, AlertCircle, TrendingUp, CheckCircle, Clock, FileCheck } from 'lucide-react';
import { Job, InventoryItem, AppState, formatCurrency, calculateMonthRevenue } from '../types';

interface DashboardProps {
    state: AppState;
    onNavigate: (route: any) => void;
    onCreateJob: (isQuick: boolean) => void;
}

const Dashboard: React.FC<DashboardProps> = ({ state, onNavigate, onCreateJob }) => {
    const activeJobs = state.jobs.filter(j => j.status === 'Open' || j.status === 'Estimate').length;
    const completedJobs = state.jobs.filter(j => j.status === 'Completed').length;
    const closedJobs = state.jobs.filter(j => j.status === 'Closed').length;
    const lowStockItems = state.inventory.filter(i => i.stock <= i.minStock && i.stock !== -1); // -1 is infinite service
    const monthRevenue = calculateMonthRevenue(state.jobs);

    return (
        <div className="pb-20 pt-4 px-4 space-y-6">
            {/* Header */}
            <div className="flex items-center space-x-3 mb-6">
                <div className="w-10 h-10 bg-indigo-600 rounded-lg flex items-center justify-center text-white font-bold text-xl">
                    G
                </div>
                <div>
                    <h1 className="text-xl font-bold text-slate-900">{state.profile.shopName}</h1>
                    <p className="text-xs text-slate-500">Garage Management System</p>
                </div>
            </div>

            {/* Financial Overview */}
            <div className="bg-gradient-to-r from-indigo-600 to-indigo-800 rounded-2xl p-5 text-white shadow-lg relative overflow-hidden">
                <div className="absolute right-0 top-0 opacity-10 transform translate-x-4 -translate-y-4">
                    <TrendingUp size={120} />
                </div>
                <p className="text-indigo-100 text-sm font-medium mb-1">Revenue (This Month)</p>
                <h2 className="text-3xl font-bold">{formatCurrency(monthRevenue)}</h2>
                <div className="mt-4 flex items-center text-indigo-100 text-xs bg-white/10 w-fit px-2 py-1 rounded-lg">
                    <CheckCircle size={12} className="mr-1" />
                    {closedJobs} Invoices generated
                </div>
            </div>

            {/* Quick Actions */}
            <div>
                <h3 className="section-title mb-3 font-semibold text-slate-800">Quick Actions</h3>
                <div className="grid grid-cols-2 gap-3">
                    <button
                        onClick={() => onCreateJob(false)}
                        className="flex flex-col items-center justify-center p-4 bg-white rounded-xl shadow-sm border border-slate-100 active:scale-95 transition-transform"
                    >
                        <div className="w-12 h-12 bg-indigo-50 text-indigo-600 rounded-full flex items-center justify-center mb-2">
                            <Plus size={24} />
                        </div>
                        <span className="text-sm font-medium text-slate-700">New Job Card</span>
                    </button>

                    <button
                        onClick={() => onCreateJob(true)}
                        className="flex flex-col items-center justify-center p-4 bg-white rounded-xl shadow-sm border border-slate-100 active:scale-95 transition-transform"
                    >
                        <div className="w-12 h-12 bg-amber-50 text-amber-600 rounded-full flex items-center justify-center mb-2">
                            <Zap size={24} />
                        </div>
                        <span className="text-sm font-medium text-slate-700">Quick Bill</span>
                    </button>

                    <button
                        onClick={() => onNavigate('inventory')}
                        className="flex flex-col items-center justify-center p-4 bg-white rounded-xl shadow-sm border border-slate-100 active:scale-95 transition-transform"
                    >
                        <div className="w-12 h-12 bg-emerald-50 text-emerald-600 rounded-full flex items-center justify-center mb-2">
                            <ShoppingBag size={24} />
                        </div>
                        <span className="text-sm font-medium text-slate-700">Add Stock</span>
                    </button>

                    <button
                        onClick={() => onNavigate('cashbook')}
                        className="flex flex-col items-center justify-center p-4 bg-white rounded-xl shadow-sm border border-slate-100 active:scale-95 transition-transform"
                    >
                        <div className="w-12 h-12 bg-rose-50 text-rose-600 rounded-full flex items-center justify-center mb-2">
                            <BookOpen size={24} />
                        </div>
                        <span className="text-sm font-medium text-slate-700">Cashbook</span>
                    </button>
                </div>
            </div>

            {/* Status Cards */}
            <div>
                <h3 className="section-title mb-3 font-semibold text-slate-800">Job Status</h3>
                <div className="grid grid-cols-3 gap-3 text-center">
                    <div
                        onClick={() => onNavigate('jobs')}
                        className="bg-white p-3 rounded-xl shadow-sm border border-slate-100 cursor-pointer"
                    >
                        <div className="text-blue-600 mb-1 flex justify-center"><Clock size={20} /></div>
                        <div className="text-2xl font-bold text-slate-800">{activeJobs}</div>
                        <div className="text-xs text-slate-500">Active</div>
                    </div>

                    <div
                        onClick={() => onNavigate('jobs')}
                        className="bg-white p-3 rounded-xl shadow-sm border border-slate-100 cursor-pointer"
                    >
                        <div className="text-green-600 mb-1 flex justify-center"><CheckCircle size={20} /></div>
                        <div className="text-2xl font-bold text-slate-800">{completedJobs}</div>
                        <div className="text-xs text-slate-500">Done</div>
                    </div>

                    <div
                        onClick={() => onNavigate('jobs')}
                        className="bg-white p-3 rounded-xl shadow-sm border border-slate-100 cursor-pointer"
                    >
                        <div className="text-slate-600 mb-1 flex justify-center"><FileCheck size={20} /></div>
                        <div className="text-2xl font-bold text-slate-800">{closedJobs}</div>
                        <div className="text-xs text-slate-500">Closed</div>
                    </div>
                </div>
            </div>

            {/* Low Stock Alert */}
            {lowStockItems.length > 0 && (
                <div className="bg-red-50 border border-red-100 rounded-xl p-4">
                    <div className="flex items-center justify-between mb-3">
                        <div className="flex items-center text-red-700">
                            <AlertCircle size={20} className="mr-2" />
                            <h3 className="font-semibold">Low Stock Alert</h3>
                        </div>
                        <span className="badge bg-red-200 text-red-800">{lowStockItems.length} items</span>
                    </div>
                    <div className="space-y-2">
                        {lowStockItems.slice(0, 3).map(item => (
                            <div key={item.id} className="flex justify-between text-sm text-red-700/80 border-b border-red-100 last:border-0 pb-1 last:pb-0">
                                <span>{item.name}</span>
                                <span className="font-medium">{item.stock} left</span>
                            </div>
                        ))}
                        {lowStockItems.length > 3 && (
                            <button
                                onClick={() => onNavigate('inventory')}
                                className="text-xs text-red-600 font-medium pt-1 hover:underline"
                            >
                                View all low stock items &rarr;
                            </button>
                        )}
                    </div>
                </div>
            )}
        </div>
    );
};

export default Dashboard;
