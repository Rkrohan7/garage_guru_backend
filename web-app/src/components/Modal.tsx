import React from 'react';
import { X } from 'lucide-react';

interface ModalProps {
    isOpen: boolean;
    onClose: () => void;
    title: string;
    children: React.ReactNode;
    size?: 'full' | 'large' | 'medium';
}

const Modal: React.FC<ModalProps> = ({ isOpen, onClose, title, children, size = 'full' }) => {
    if (!isOpen) return null;

    const sizeClasses = {
        full: 'min-h-screen md:min-h-0 md:max-h-[90vh]',
        large: 'max-h-[90vh]',
        medium: 'max-h-[80vh]',
    };

    return (
        <>
            {/* Overlay */}
            <div
                className="modal-overlay"
                onClick={onClose}
            />

            {/* Modal Container */}
            <div className="modal-container">
                <div className={`modal-content ${sizeClasses[size]}`}>
                    {/* Header */}
                    <div className="sticky top-0 bg-white border-b border-slate-200 px-4 py-4 flex items-center justify-between z-10">
                        <h2 className="text-lg font-semibold text-slate-900">{title}</h2>
                        <button
                            onClick={onClose}
                            className="p-2 hover:bg-slate-100 rounded-full transition-colors touch-target"
                        >
                            <X size={24} />
                        </button>
                    </div>

                    {/* Content */}
                    <div className="overflow-y-auto hide-scrollbar">
                        {children}
                    </div>
                </div>
            </div>
        </>
    );
};

export default Modal;
