/**
 * FashionStore — Global App JS
 * Handles: Toast, Mobile Nav, Navbar scroll, Skeleton loaders, AJAX cart
 */
'use strict';

/* === TOAST NOTIFICATION SYSTEM =========================================== */
const Toast = {
  container: null,

  init() {
    if (!document.getElementById('toast-container')) {
      this.container = document.createElement('div');
      this.container.id = 'toast-container';
      document.body.appendChild(this.container);
    } else {
      this.container = document.getElementById('toast-container');
    }
  },

  show(message, type = 'success', duration = 3500) {
    this.init();
    const icons = { success: '✓', error: '✕', info: 'ℹ' };
    const toast = document.createElement('div');
    toast.className = `toast toast--${type}`;
    toast.innerHTML = `
      <span style="font-size:16px;flex-shrink:0">${icons[type] || icons.success}</span>
      <span>${message}</span>
    `;
    this.container.appendChild(toast);
    setTimeout(() => {
      toast.style.animation = 'toastOut 300ms ease forwards';
      setTimeout(() => toast.remove(), 300);
    }, duration);
  }
};

/* === NAVBAR SCROLL EFFECT ================================================ */
function initNavbarScroll() {
  const navbar = document.querySelector('.navbar');
  if (!navbar) return;
  const handler = () => navbar.classList.toggle('scrolled', window.scrollY > 20);
  window.addEventListener('scroll', handler, { passive: true });
  handler();
}

/* === MOBILE NAVIGATION =================================================== */
function initMobileNav() {
  const toggle = document.querySelector('.navbar__mobile-toggle');
  const overlay = document.querySelector('.mobile-drawer-overlay');
  const drawer = document.querySelector('.mobile-drawer');
  if (!toggle || !overlay || !drawer) return;

  function open() { overlay.classList.add('open'); drawer.classList.add('open'); document.body.style.overflow = 'hidden'; }
  function close() { overlay.classList.remove('open'); drawer.classList.remove('open'); document.body.style.overflow = ''; }

  toggle.addEventListener('click', open);
  overlay.addEventListener('click', close);
  drawer.querySelector('.mobile-drawer__close')?.addEventListener('click', close);
}

/* === WISHLIST BUTTON ===================================================== */
function initWishlistButtons() {
  document.querySelectorAll('[data-wishlist-btn]').forEach(btn => {
    btn.addEventListener('click', async (e) => {
      e.preventDefault();
      e.stopPropagation();
      const productId = btn.dataset.productId;
      const action = btn.dataset.active === 'true' ? 'remove' : 'add';
      const ctx = document.querySelector('meta[name="ctx"]')?.content || '';

      try {
        const params = new URLSearchParams();
        params.append('action', action);
        params.append('productId', productId);
        const res = await fetch(`${ctx}/wishlist`, { 
          method: 'POST', 
          headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
          body: params.toString() 
        });
        if (res.ok) {
          const isNowActive = action === 'add';
          btn.dataset.active = String(isNowActive);
          btn.classList.toggle('active', isNowActive);
          btn.title = isNowActive ? 'Remove from wishlist' : 'Add to wishlist';
          Toast.show(isNowActive ? 'Added to wishlist' : 'Removed from wishlist', 'success');
        }
      } catch (err) {
        Toast.show('Could not update wishlist. Please try again.', 'error');
      }
    });
  });
}

/* === PRODUCT GALLERY THUMBNAILS ========================================== */
function initProductGallery() {
  const thumbs = document.querySelectorAll('.product-gallery__thumb');
  const mainImg = document.querySelector('.product-gallery__main img');
  if (!thumbs.length || !mainImg) return;

  thumbs.forEach(thumb => {
    thumb.addEventListener('click', () => {
      mainImg.src = thumb.dataset.src;
      thumbs.forEach(t => t.classList.remove('active'));
      thumb.classList.add('active');
    });
  });
}

/* === VARIANT SELECTION =================================================== */
function initVariantSelection() {
  const sizeOptions = document.querySelectorAll('.size-option[data-variant]');
  const colorOptions = document.querySelectorAll('.color-option[data-variant]');
  const priceEl = document.getElementById('variant-price');
  const stockEl = document.getElementById('variant-stock');
  const skuEl = document.getElementById('variant-sku');
  const variantIdInput = document.getElementById('selected-variant-id');
  const addCartBtn = document.getElementById('add-to-cart-btn');

  function selectVariant(variantId, price, stock, sku) {
    if (priceEl) priceEl.textContent = '₹' + parseFloat(price).toFixed(2);
    if (skuEl) skuEl.textContent = 'SKU: ' + sku;
    if (variantIdInput) variantIdInput.value = variantId;
    if (addCartBtn) addCartBtn.disabled = stock <= 0;
    if (stockEl) {
      stockEl.textContent = stock <= 0 ? 'Out of stock' : (stock <= 5 ? `Only ${stock} left` : 'In stock');
      stockEl.className = 'stock-info ' + (stock <= 0 ? 'stock-info--out' : stock <= 5 ? 'stock-info--low' : 'stock-info--in');
    }
  }

  [...sizeOptions, ...colorOptions].forEach(opt => {
    opt.addEventListener('click', () => {
      opt.closest('.size-options, .color-options')?.querySelectorAll('[data-variant]').forEach(o => o.classList.remove('selected'));
      opt.classList.add('selected');
      const { variantId, price, stock, sku } = opt.dataset;
      if (variantId) selectVariant(variantId, price, stock, sku);
    });
  });
}

/* === QUANTITY SELECTOR =================================================== */
function initQuantitySelector() {
  document.querySelectorAll('.quantity-selector').forEach(sel => {
    const val = sel.querySelector('.quantity-selector__val');
    sel.querySelector('.quantity-selector__btn--dec')?.addEventListener('click', () => {
      const n = parseInt(val.value) || 1;
      if (n > 1) val.value = n - 1;
    });
    sel.querySelector('.quantity-selector__btn--inc')?.addEventListener('click', () => {
      const n = parseInt(val.value) || 1;
      const max = parseInt(val.max) || 99;
      if (n < max) val.value = n + 1;
    });
  });
}

/* === INLINE FORM VALIDATION ============================================== */
function initFormValidation() {
  document.querySelectorAll('[data-validate]').forEach(form => {
    form.addEventListener('submit', (e) => {
      let valid = true;
      form.querySelectorAll('[required]').forEach(field => {
        const errEl = field.nextElementSibling;
        if (!field.value.trim()) {
          field.classList.add('input--error');
          if (errEl?.classList.contains('input-error-msg')) errEl.textContent = 'This field is required.';
          valid = false;
        } else {
          field.classList.remove('input--error');
          if (errEl?.classList.contains('input-error-msg')) errEl.textContent = '';
        }
      });
      if (!valid) {
        e.preventDefault();
      } else {
        const submitBtn = form.querySelector('button[type="submit"]');
        if (submitBtn) {
          submitBtn.style.opacity = '0.7';
          submitBtn.style.pointerEvents = 'none';
          // Delaying the actual disabled attribute to ensure form data is sent properly
          setTimeout(() => { submitBtn.disabled = true; }, 10);
        }
      }
    });
  });
}

/* === MOBILE FILTER DRAWER ================================================ */
function initFilterDrawer() {
  const btn = document.querySelector('.mobile-filter-btn');
  const sidebar = document.querySelector('.filter-sidebar');
  const closeBtn = document.querySelector('.filter-drawer-close');
  if (!btn || !sidebar) return;
  btn.addEventListener('click', () => sidebar.classList.toggle('mobile-open'));
  closeBtn?.addEventListener('click', () => sidebar.classList.remove('mobile-open'));
}

/* === FLASH MESSAGES → TOASTS ============================================= */
function initFlashToasts() {
  const flash = document.querySelector('[data-flash]');
  if (flash) {
    const { type, message } = flash.dataset;
    if (message) Toast.show(message, type || 'success');
    flash.remove();
  }
}

/* === INIT ================================================================ */
document.addEventListener('DOMContentLoaded', () => {
  initNavbarScroll();
  initMobileNav();
  initWishlistButtons();
  initProductGallery();
  initVariantSelection();
  initQuantitySelector();
  initFormValidation();
  initFilterDrawer();
  initFlashToasts();
});
