#!/bin/bash
# ============================================================
#  Installeur signature Evolytics — TAO  (Apple Mail / macOS)
#  Double-cliquez ce fichier. Si macOS bloque : clic droit > Ouvrir.
# ============================================================
set -u
SIG_NAME="Tao"

echo "============================================================"
echo "   Installation de la signature Evolytics — $SIG_NAME"
echo "============================================================"
echo

# 1) Mail doit etre completement ferme
if pgrep -x Mail >/dev/null 2>&1; then
  echo "/!\\  Apple Mail est OUVERT."
  echo "    -> Quittez Mail completement (Cmd+Q), puis relancez ce fichier."
  echo
  read -p "Appuyez sur Entree pour fermer..." _
  exit 1
fi

# 2) Contenu de la signature
TMP="$(mktemp)"
cat > "$TMP" <<'EVOSIGEOF'
Content-Transfer-Encoding: 8bit
Content-Type: text/html; charset=utf-8
Message-Id: <EVO-TAO-0001@evolytics.fr>
Mime-Version: 1.0

<!-- ===== Signature Evolytics — Tao Benaouda (copier la table ci-dessous) ===== -->
<table class="evo-card" role="presentation" cellpadding="0" cellspacing="0" border="0" width="440" style="width:100%;max-width:440px;background-color:#F8F8F8;border:1px solid #E6E6E6;border-radius:12px;border-collapse:separate;">
  <tr>
    <td class="evo-pad" style="padding:22px 24px;">

      <!-- Identité : photo cerclée | filet vert | nom + rôle + contacts -->
      <table role="presentation" cellpadding="0" cellspacing="0" border="0" width="100%" style="width:100%;">
        <tr>
          <td class="evo-ringcell" valign="middle" width="92" style="width:92px;">
            <table role="presentation" cellpadding="0" cellspacing="0" border="0">
              <tr>
                <td style="background-color:#059669;border-radius:50%;padding:3px;font-size:0;line-height:0;">
                  <img class="evo-photo" src="https://cdn.jsdelivr.net/gh/mattoliveri/evolytics-signature-assets@546d22206cc08ec936ff26da7b782054915a5eaf/tao_avatar.jpg" width="76" height="76" alt="Tao Benaouda" style="display:block;width:76px;height:76px;border-radius:50%;border:3px solid #F8F8F8;">
                </td>
              </tr>
            </table>
          </td>
          <td class="evo-textcell" valign="middle" width="100%" style="width:100%;padding-left:22px;">

            <div class="evo-name" style="font-family:'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;font-size:19px;line-height:1.2;color:#1A1A1A;font-weight:700;letter-spacing:-0.2px;">Tao <span style="text-transform:uppercase;">Benaouda</span></div>
            <div style="font-family:'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;font-size:13px;color:#6B7280;padding-top:3px;">Business &amp; Op&eacute;rations</div>

            <div style="margin-top:12px;font-size:0;">
              <span style="display:inline-block;white-space:nowrap;vertical-align:middle;margin-right:20px;line-height:22px;"><img src="https://cdn.jsdelivr.net/gh/mattoliveri/evolytics-signature-assets@546d22206cc08ec936ff26da7b782054915a5eaf/globe.png" width="18" height="18" alt="" style="display:inline-block;vertical-align:middle;border:0;"><a href="https://evolytics.fr" style="display:inline-block;vertical-align:middle;padding-left:8px;font-family:'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;font-size:13px;font-weight:500;color:#1A1A1A;text-decoration:none;">evolytics.fr</a></span><span style="display:inline-block;white-space:nowrap;vertical-align:middle;margin-right:20px;line-height:22px;"><img src="https://cdn.jsdelivr.net/gh/mattoliveri/evolytics-signature-assets@546d22206cc08ec936ff26da7b782054915a5eaf/linkedin.png" width="18" height="18" alt="" style="display:inline-block;vertical-align:middle;border:0;"><a href="https://www.linkedin.com/in/taobenaouda/" style="display:inline-block;vertical-align:middle;padding-left:8px;font-family:'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Helvetica Neue', Arial, sans-serif;font-size:13px;font-weight:500;color:#1A1A1A;text-decoration:none;">LinkedIn</a></span>
            </div>

          </td>
          <td valign="top" align="right" width="40" style="width:40px;">
            <img src="https://cdn.jsdelivr.net/gh/mattoliveri/evolytics-signature-assets@546d22206cc08ec936ff26da7b782054915a5eaf/logo-e.png" width="32" height="28" alt="Evolytics" style="display:block;border:0;">
          </td>
        </tr>
      </table>

    </td>
  </tr>
</table>
<!-- ===== Fin signature ===== -->
EVOSIGEOF

# 3) Localiser les dossiers Signatures (local + iCloud)
DIRS=()
for d in "$HOME/Library/Mail/"V*/MailData/Signatures \
         "$HOME/Library/Mobile Documents/com~apple~mail/Data/"V*/Signatures; do
  [ -d "$d" ] && DIRS+=("$d")
done
if [ ${#DIRS[@]} -eq 0 ]; then
  echo "X  Aucun dossier de signatures Apple Mail trouve."
  echo "   Ouvrez Mail une fois, creez une signature nommee « $SIG_NAME », puis reessayez."
  read -p "Entree pour fermer..." _; exit 1
fi

# 4) Trouver l'identifiant de la signature nommee "Tao"
UUID=""
for d in "${DIRS[@]}"; do
  plist="$d/AllSignatures.plist"
  [ -f "$plist" ] || continue
  i=0
  while nm=$(/usr/libexec/PlistBuddy -c "Print :$i:SignatureName" "$plist" 2>/dev/null); do
    if [ "$nm" = "$SIG_NAME" ]; then
      UUID=$(/usr/libexec/PlistBuddy -c "Print :$i:SignatureUniqueId" "$plist" 2>/dev/null)
      break
    fi
    i=$((i+1))
  done
  [ -n "$UUID" ] && break
done

if [ -z "$UUID" ]; then
  echo "!  Aucune signature nommee « $SIG_NAME » n'existe encore dans Mail."
  echo
  echo "   A FAIRE D'ABORD :"
  echo "   1. Ouvrez Mail  ->  Reglages  ->  Signatures"
  echo "   2. Cliquez «+», nommez-la EXACTEMENT :  $SIG_NAME"
  echo "      (tapez un texte quelconque dedans, peu importe)"
  echo "   3. A droite, choisissez cette signature pour le compte de Tao"
  echo "   4. Quittez Mail (Cmd+Q)"
  echo "   5. Relancez ce fichier (double-clic)."
  echo
  read -p "Entree pour fermer..." _; exit 1
fi

echo "OK  Signature « $SIG_NAME » trouvee (id ${UUID})."
echo

# 5) Injecter + verrouiller dans chaque emplacement
COUNT=0
for d in "${DIRS[@]}"; do
  f="$d/$UUID.mailsignature"
  [ -f "$f" ] || continue
  chflags nouchg "$f" 2>/dev/null
  cp "$TMP" "$f"
  chflags uchg "$f"
  COUNT=$((COUNT+1))
  echo "   installe -> $f"
done
rm -f "$TMP"

echo
if [ "$COUNT" -gt 0 ]; then
  echo "=== TERMINE ! ==="
  echo "Rouvrez Mail -> Nouveau message : la signature « $SIG_NAME » s'affiche,"
  echo "avec la photo ronde, le logo en haut a droite et le fond gris clair."
  echo
  echo "/!\\  Ne refaites JAMAIS de copier-coller dans Reglages > Signatures :"
  echo "    c'est ce qui casse la mise en page (images geantes)."
else
  echo "X  Fichier de signature introuvable. Recreez la signature « $SIG_NAME » et reessayez."
fi
echo
read -p "Appuyez sur Entree pour fermer cette fenetre..." _
