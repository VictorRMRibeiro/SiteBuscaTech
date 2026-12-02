(() => {
  const measurementId = window.BUSCATECH_GA4_ID;
  const isValidMeasurementId = typeof measurementId === 'string' && /^G-[A-Z0-9]+$/i.test(measurementId);
  const isProductionSite = window.location.hostname === 'victorrmribeiro.github.io';

  if (!isValidMeasurementId || !isProductionSite) return;

  window.dataLayer = window.dataLayer || [];
  window.gtag = window.gtag || function gtag() {
    window.dataLayer.push(arguments);
  };
  window.gtag('js', new Date());
  window.gtag('config', measurementId);

  const tag = document.createElement('script');
  tag.async = true;
  tag.src = `https://www.googletagmanager.com/gtag/js?id=${encodeURIComponent(measurementId)}`;
  document.head.appendChild(tag);
})();