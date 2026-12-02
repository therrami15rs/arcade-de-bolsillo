"""Genera Guia_de_instalacion.pdf (requiere: pip install reportlab).
Uso: python tool/generar_guia_pdf.py   (desde la carpeta del proyecto)"""
import os
from reportlab.lib.pagesizes import letter
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, Image
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.units import cm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont

# Fuente con acentos: DejaVu (Linux) o Arial (Windows)
for normal, negrita in [('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'),
                        (r'C:\Windows\Fonts\arial.ttf', r'C:\Windows\Fonts\arialbd.ttf')]:
    if os.path.exists(normal):
        pdfmetrics.registerFont(TTFont('S', normal)); pdfmetrics.registerFont(TTFont('SB', negrita)); break
pdfmetrics.registerFontFamily('S', normal='S', bold='SB', italic='S', boldItalic='SB')

MOR = colors.HexColor('#2d1f5a'); AMA = colors.HexColor('#b8860b'); GRIS = colors.HexColor('#cccccc'); CAB = colors.HexColor('#eeeaf7')
T = ParagraphStyle('t', fontName='SB', fontSize=22, leading=27, textColor=MOR, spaceAfter=3)
ST = ParagraphStyle('st', fontName='S', fontSize=10.5, leading=14, textColor=colors.HexColor('#555555'))
H = ParagraphStyle('h', fontName='SB', fontSize=14.5, leading=18, textColor=MOR, spaceBefore=11, spaceAfter=5)
B = ParagraphStyle('b', fontName='S', fontSize=10.3, leading=14, spaceAfter=3)
N = ParagraphStyle('n', parent=B, leftIndent=17, firstLineIndent=-17)
NOTE = ParagraphStyle('note', parent=B, fontSize=9.6, leading=13, textColor=colors.HexColor('#5a3a00'), spaceAfter=0)

def num(i, t): return Paragraph(f'<b>{i}.</b>&nbsp;&nbsp;{t}', N)
def caja(t):
    tb = Table([[Paragraph(t, NOTE)]], colWidths=[16.6 * cm])
    tb.setStyle(TableStyle([('BACKGROUND', (0, 0), (-1, -1), colors.HexColor('#fff4d6')), ('BOX', (0, 0), (-1, -1), .6, AMA),
                            ('LEFTPADDING', (0, 0), (-1, -1), 8), ('RIGHTPADDING', (0, 0), (-1, -1), 8),
                            ('TOPPADDING', (0, 0), (-1, -1), 5), ('BOTTOMPADDING', (0, 0), (-1, -1), 5)]))
    return tb
def tabla(filas, anchos):
    tb = Table([[Paragraph(c, B) for c in f] for f in filas], colWidths=anchos, repeatRows=1)
    tb.setStyle(TableStyle([('GRID', (0, 0), (-1, -1), .5, GRIS), ('BACKGROUND', (0, 0), (-1, 0), CAB), ('VALIGN', (0, 0), (-1, -1), 'TOP')]))
    return tb

s = []
hdr = Table([[Image('assets/icon/icon.png', 2.1 * cm, 2.1 * cm),
              [Paragraph('Arcade de bolsillo', T), Paragraph('Guía de instalación para Windows y Android · 10 juegos que funcionan sin internet', ST)]]],
            colWidths=[2.7 * cm, 13.9 * cm])
hdr.setStyle(TableStyle([('VALIGN', (0, 0), (-1, -1), 'MIDDLE')]))
s += [hdr, Spacer(1, 6), Paragraph('Recibiste dos archivos. Usa solo el que corresponda a tu equipo:', B),
      tabla([['<b>Archivo</b>', '<b>Para</b>'],
             ['<b>Instalar_ArcadeDeBolsillo_</b><i>versión</i><b>.exe</b>', 'Computadora con Windows 10 u 11 (64 bits)'],
             ['<b>ArcadeDeBolsillo_</b><i>versión</i><b>.apk</b>', 'Celular o tableta con Android 7.0 o más nuevo']], [8.6 * cm, 8 * cm])]

s.append(Paragraph('Windows', H))
for i, t in enumerate([
    'Copia el archivo <b>Instalar_ArcadeDeBolsillo_….exe</b> a tu computadora (por USB, correo, Drive o WhatsApp Web) y dale <b>doble clic</b>.',
    'Si aparece la ventana azul <b>"Windows protegió su PC"</b>: da clic en <b>Más información</b> y luego en <b>Ejecutar de todas formas</b>. Aparece porque la app no está firmada por una empresa; es normal en apps caseras.',
    'Si Windows pregunta <b>"¿Quieres permitir que esta aplicación haga cambios?"</b>, responde <b>Sí</b>. (Normalmente no lo pregunta: se instala solo para tu usuario.)',
    'En el asistente deja marcada la casilla <b>Crear un acceso directo en el escritorio</b> y da clic en <b>Siguiente</b> e <b>Instalar</b>.',
    'Al terminar deja marcada <b>Ejecutar Arcade de bolsillo</b> y da clic en <b>Finalizar</b>. ¡Listo para jugar!',
    'Para abrirlo después usa el ícono del castillo en el <b>Escritorio</b> o búscalo en el menú <b>Inicio</b>.',
    'Para desinstalarlo: <b>Configuración → Aplicaciones → Aplicaciones instaladas → Arcade de bolsillo → Desinstalar</b>.'], 1):
    s.append(num(i, t))
s += [Spacer(1, 4), caja('<b>Para actualizar</b> a una versión nueva solo instala el nuevo archivo encima: tus récords se conservan.')]

s.append(Paragraph('Android', H))
for i, t in enumerate([
    'Copia el archivo <b>ArcadeDeBolsillo_….apk</b> al celular (por cable, WhatsApp, Drive o correo) y tócalo para abrirlo. Si no lo encuentras, abre la app <b>Archivos</b> → <b>Descargas</b>.',
    'Si dice <b>"Por seguridad, tu teléfono no permite instalar apps desconocidas de esta fuente"</b>: toca <b>Configuración</b>, activa <b>Permitir de esta fuente</b> y regresa con la flecha de atrás.',
    'Toca <b>Instalar</b>.',
    'Si aparece <b>Google Play Protect</b> ("App no reconocida" o "Bloqueada por Play Protect"): toca <b>Más detalles</b> y luego <b>Instalar de todas formas</b>. Aparece porque la app no viene de la Play Store.',
    'Si Play Protect ofrece <b>"Enviar app para análisis"</b>, puedes tocar <b>No enviar</b>; no afecta la instalación.',
    'Toca <b>Abrir</b>. El ícono del castillo queda en tu pantalla de apps.',
    'Para jugar <b>Asedio de Castillos</b> gira el celular en horizontal (activa la <b>Rotación automática</b> en el panel de arriba).'], 1):
    s.append(num(i, t))
s += [Spacer(1, 4), caja('<b>Después de instalar</b> puedes volver a desactivar el permiso en <b>Ajustes → Aplicaciones → Acceso especial → Instalar apps desconocidas</b>.')]

s.append(Paragraph('Si algo no funciona', H))
s.append(tabla([['<b>Problema</b>', '<b>Qué hacer</b>'],
    ['Windows: el instalador no abre o se cierra solo', 'Clic derecho sobre el archivo → <b>Propiedades</b> → marca <b>Desbloquear</b> → Aceptar, y vuelve a abrirlo. Revisa que tu antivirus no lo haya puesto en cuarentena.'],
    ['Windows 10: la app abre en blanco o no abre', 'Instala <b>Microsoft Edge WebView2 Runtime</b> desde la página oficial de Microsoft (gratis) y vuelve a abrir el juego.'],
    ['Windows: "Falta VCRUNTIME140.dll" o "MSVCP140.dll"', 'Instala <b>Microsoft Visual C++ Redistributable (x64)</b> desde la página oficial de Microsoft.'],
    ['Android: "La app no se instaló" o "conflicto con un paquete existente"', 'Tienes otra versión firmada distinto. <b>Desinstala</b> el Arcade anterior (mantén presionado el ícono → Desinstalar) y vuelve a instalar. Se borran los récords de esa versión.'],
    ['Android: "Error al analizar el paquete"', 'El archivo llegó incompleto: cópialo o descárgalo otra vez. Requiere Android 7.0 o más nuevo.'],
    ['Se queda en negro o aparece un recuadro rojo', 'Cierra la app por completo y ábrela de nuevo. Si sigue igual, toma <b>captura de pantalla</b> del mensaje y envíala a quien te pasó la app.'],
    ['No se oye el sonido', 'Sube el volumen multimedia y revisa que arriba diga <b>Sonido: sí</b> y <b>Música: sí</b>.'],
    ['Se perdieron mis récords', 'Se guardan en cada equipo. Se borran al desinstalar o al usar <b>Borrar datos</b> de la app.']],
    [5.6 * cm, 11 * cm]))

def pie(c, d):
    c.setFont('S', 8.5); c.setFillColor(colors.grey)
    c.drawString(2.2 * cm, 1.2 * cm, 'Arcade de bolsillo · Guía de instalación'); c.drawRightString(letter[0] - 2.2 * cm, 1.2 * cm, f'Página {d.page}')
SimpleDocTemplate('Guia_de_instalacion.pdf', pagesize=letter, leftMargin=2.2 * cm, rightMargin=2.2 * cm, topMargin=1.6 * cm,
                  bottomMargin=1.9 * cm, title='Arcade de bolsillo - Guía de instalación', author='Ramiro Rojas').build(s, onFirstPage=pie, onLaterPages=pie)
print('Listo: Guia_de_instalacion.pdf')
