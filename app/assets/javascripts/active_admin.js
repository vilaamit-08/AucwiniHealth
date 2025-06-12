//= require active_admin/base
//= require_tree .

document.addEventListener('DOMContentLoaded', () => {
  const downloadLinks = document.querySelectorAll('.download_links a');

  downloadLinks.forEach(link => {
    const text = link.textContent.trim().toLowerCase();

    if (text === 'csv') {
      link.textContent = 'XML'; // ✅ Rename CSV to XML
    }

    if (text === 'xml') {
      link.style.display = 'none'; // ✅ Optional: remove actual XML link
    }
  });
});
