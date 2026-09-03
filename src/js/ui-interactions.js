// UI Interactions - Hotel Umaru
export function initUIInteractions() {
  const header = document.querySelector('.site-header');
  const menuToggle = document.querySelector('.menu-toggle');
  const mobileDrawer = document.querySelector('.mobile-drawer');
  const drawerOverlay = document.querySelector('.drawer-overlay');
  const navLinks = document.querySelectorAll('.nav-link, .mobile-nav-link');

  // Sticky Header Effect on Scroll
  window.addEventListener('scroll', () => {
    if (window.scrollY > 40) {
      header?.classList.add('scrolled');
    } else {
      header?.classList.remove('scrolled');
    }
  });

  // Mobile Drawer Toggle
  function toggleDrawer(open) {
    const shouldOpen = open !== undefined ? open : !mobileDrawer?.classList.contains('open');
    mobileDrawer?.classList.toggle('open', shouldOpen);
    drawerOverlay?.classList.toggle('active', shouldOpen);
    menuToggle?.classList.toggle('active', shouldOpen);
    document.body.style.overflow = shouldOpen ? 'hidden' : '';
  }

  menuToggle?.addEventListener('click', () => toggleDrawer());
  drawerOverlay?.addEventListener('click', () => toggleDrawer(false));

  // Close Drawer on Link Click
  navLinks.forEach(link => {
    link.addEventListener('click', () => {
      toggleDrawer(false);
    });
  });

  // Booking Form Date Default Values (Today & Tomorrow)
  const checkinInput = document.getElementById('checkin');
  const checkoutInput = document.getElementById('checkout');
  if (checkinInput && checkoutInput) {
    const today = new Date();
    const tomorrow = new Date();
    tomorrow.setDate(today.getDate() + 1);

    const formatDate = (date) => date.toISOString().split('T')[0];
    checkinInput.value = formatDate(today);
    checkinInput.min = formatDate(today);
    checkoutInput.value = formatDate(tomorrow);
    checkoutInput.min = formatDate(tomorrow);

    checkinInput.addEventListener('change', () => {
      if (checkinInput.value >= checkoutInput.value) {
        const nextDay = new Date(checkinInput.value);
        nextDay.setDate(nextDay.getDate() + 1);
        checkoutInput.value = formatDate(nextDay);
        checkoutInput.min = formatDate(nextDay);
      }
    });
  }

  // Booking Button Redirect to WhatsApp with Query Parameters
  const bookingForm = document.getElementById('booking-bar-form');
  bookingForm?.addEventListener('submit', (e) => {
    e.preventDefault();
    const checkin = checkinInput?.value || 'No especificado';
    const checkout = checkoutInput?.value || 'No especificado';
    const guests = document.getElementById('guests')?.value || '2 Adultos';
    
    const message = encodeURIComponent(
      `¡Hola Hotel Umaru! Deseo consultar disponibilidad para mi estadía:\n- Llegada: ${checkin}\n- Salida: ${checkout}\n- Huéspedes: ${guests}\n¿Tienen habitaciones disponibles?`
    );
    window.open(`https://wa.me/51966402443?text=${message}`, '_blank');
  });
}
