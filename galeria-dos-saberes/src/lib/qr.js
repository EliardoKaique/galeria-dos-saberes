import QRCode from 'qrcode';
export async function makeQr(value, size=320) {
  return QRCode.toDataURL(value, {width:size, margin:2, errorCorrectionLevel:'H', color:{dark:'#073b70',light:'#ffffff'}});
}
export async function shareQr(dataUrl, title) {
  const blob = await (await fetch(dataUrl)).blob();
  const file = new File([blob], 'qrcode-galeria.png', {type:'image/png'});
  if (navigator.canShare?.({files:[file]})) return navigator.share({title, files:[file]});
  const a = document.createElement('a'); a.href=dataUrl; a.download='qrcode-galeria.png'; a.click();
}
