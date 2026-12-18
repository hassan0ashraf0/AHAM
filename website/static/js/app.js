document.addEventListener('DOMContentLoaded', () => {
  document.querySelectorAll('img[data-fallback]').forEach((img) => {
    const fallback = () => {
      if (img.dataset.fallback && img.src !== new URL(img.dataset.fallback, window.location.origin).href) {
        img.src = img.dataset.fallback;
      }
    };
    img.addEventListener('error', fallback);
    if (img.complete && !img.naturalWidth) fallback();
  });

  const activeNav = document.querySelector('.main-nav [aria-current="page"]');
  if (activeNav && activeNav.parentElement.scrollWidth > activeNav.parentElement.clientWidth) {
    activeNav.scrollIntoView({block: 'nearest', inline: 'nearest'});
  }

  const mainImage = document.getElementById('main-product-image');
  document.querySelectorAll('.gallery-thumb').forEach((button) => {
    button.addEventListener('click', () => {
      if (mainImage && button.dataset.image) mainImage.src = button.dataset.image;
      document.querySelectorAll('.gallery-thumb').forEach((b) => b.classList.remove('selected'));
      button.classList.add('selected');
    });
  });

  const variantSelect = document.querySelector('.add-cart-form select[name="variant_id"]');
  const quantityInput = document.querySelector('.add-cart-form input[name="quantity"]');
  const syncQuantityLimit = () => {
    if (!variantSelect || !quantityInput) return;
    const option = variantSelect.options[variantSelect.selectedIndex];
    const stock = Number(option?.dataset.stock || 0);
    quantityInput.max = Math.max(stock, 1);
    if (Number(quantityInput.value) > stock) quantityInput.value = Math.max(stock, 1);
  };
  if (variantSelect) {
    variantSelect.addEventListener('change', syncQuantityLimit);
    syncQuantityLimit();
  }

  const categorySelect = document.querySelector('select[name="category_id"]');
  const subcategorySelect = document.querySelector('select[name="subcategory_id"]');
  if (categorySelect && subcategorySelect) {
    const filterSubcategories = () => {
      const selectedCategory = categorySelect.value;
      Array.from(subcategorySelect.options).forEach((option) => {
        if (!option.value) return;
        option.hidden = option.dataset.category !== selectedCategory;
      });
      const selected = subcategorySelect.options[subcategorySelect.selectedIndex];
      if (selected && selected.hidden) {
        const firstVisible = Array.from(subcategorySelect.options).find((o) => o.value && !o.hidden);
        if (firstVisible) subcategorySelect.value = firstVisible.value;
      }
    };
    categorySelect.addEventListener('change', filterSubcategories);
    filterSubcategories();
  }


  const imagePreview = document.getElementById('image-preview');
  const imageUrlInput = document.getElementById('image-url-input');
  const imageFileInput = document.getElementById('image-file-input');
  if (imagePreview && imageUrlInput) {
    imageUrlInput.addEventListener('input', () => {
      if (!imageFileInput?.files?.length && imageUrlInput.value.trim()) imagePreview.src = imageUrlInput.value.trim();
    });
  }
  if (imagePreview && imageFileInput) {
    imageFileInput.addEventListener('change', () => {
      const file = imageFileInput.files?.[0];
      if (file && file.type.startsWith('image/')) imagePreview.src = URL.createObjectURL(file);
    });
  }


  const galleryInput = document.getElementById('gallery-file-input');
  const galleryPreview = document.getElementById('gallery-preview');
  if (galleryInput && galleryPreview) {
    galleryInput.addEventListener('change', () => {
      galleryPreview.replaceChildren();
      Array.from(galleryInput.files || []).forEach((file) => {
        if (!file.type.startsWith('image/')) return;
        const img = document.createElement('img');
        img.alt = file.name;
        img.src = URL.createObjectURL(file);
        galleryPreview.appendChild(img);
      });
    });
  }

  const variantEditor = document.getElementById('variant-editor');
  if (variantEditor) {
    const rows = document.getElementById('variant-rows');
    const template = document.getElementById('variant-template');
    const totalOutput = document.getElementById('stock-total');
    let nextIndex = rows.children.length;
    const updateTotal = () => {
      const inputs = [...rows.querySelectorAll('input[name^="variant_stock_"]')];
      const total = inputs.reduce((sum, input) => sum + (Number(input.value) || 0), 0);
      totalOutput.textContent = String(total);
      inputs.forEach(input => input.setCustomValidity(''));
      rows.querySelectorAll('.remove-variant').forEach(button => button.disabled = rows.children.length === 1);
    };
    document.getElementById('add-variant').addEventListener('click', () => {
      const row = template.content.cloneNode(true);
      row.querySelectorAll('[data-field]').forEach(input => input.name = 'variant_' + input.dataset.field + '_' + nextIndex);
      nextIndex++;
      rows.appendChild(row);
      updateTotal();
    });
    rows.addEventListener('click', event => {
      const button = event.target.closest('.remove-variant');
      if (button && rows.children.length > 1) { button.closest('.variant-row').remove(); updateTotal(); }
    });
    rows.addEventListener('input', updateTotal);
    updateTotal();
  }
});
