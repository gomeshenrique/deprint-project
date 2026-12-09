// Hook Types
export interface UseScrollProgressOptions {
  /** Offset do topo em pixels para começar a animação */
  startOffset?: number;
  /** Offset do bottom em pixels para terminar a animação */
  endOffset?: number;
}

export interface UseInViewOptions {
  threshold?: number;
  rootMargin?: string;
  triggerOnce?: boolean;
}
