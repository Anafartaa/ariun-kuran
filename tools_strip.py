"""Yayına giden JS/CSS/HTML'den açıklama satırlarını siler (kaynak kodda kalır)."""
import re
_RX_PREV = set('(,=:[!&|?{};+-*%<>~^')
_KW = ('return', 'typeof', 'case', 'do', 'else', 'in', 'of', 'new', 'delete', 'void', 'throw', 'instanceof', 'yield', 'await')

def strip_js(s):
    out = []; i = 0; n = len(s); stack = []  # stack: '`' şablon, '{' şablon içi ifade
    def prev_sig():
        j = len(out) - 1
        while j >= 0 and out[j] in ' \t\r\n': j -= 1
        return j
    while i < n:
        c = s[i]
        if stack and stack[-1] == '`':  # şablon metni
            if c == '\\': out.append(s[i:i+2]); i += 2; continue
            if c == '`': stack.pop(); out.append(c); i += 1; continue
            if c == '$' and i + 1 < n and s[i+1] == '{': stack.append('{'); out.append('${'); i += 2; continue
            out.append(c); i += 1; continue
        if c in '"\'':
            j = i + 1
            while j < n and s[j] != c:
                j += 2 if s[j] == '\\' else 1
            out.append(s[i:j+1]); i = j + 1; continue
        if c == '`': stack.append('`'); out.append(c); i += 1; continue
        if c == '{' and stack: stack.append('{'); out.append(c); i += 1; continue
        if c == '}' and stack and stack[-1] == '{': stack.pop(); out.append(c); i += 1; continue
        if c == '/' and i + 1 < n and s[i+1] == '/':
            j = s.find('\n', i); i = n if j < 0 else j; continue
        if c == '/' and i + 1 < n and s[i+1] == '*':
            j = s.find('*/', i + 2); i = n if j < 0 else j + 2
            if out and out[-1] not in ' \t\n' and i < n and s[i] not in ' \t\n;,)': out.append(' ')
            continue
        if c == '/':
            j = prev_sig(); txt = ''.join(out[max(0, j-12):j+1])
            if j < 0 or out[j] in _RX_PREV or re.search(r'(?:^|[^\w$])(?:' + '|'.join(_KW) + r')$', txt):
                k = i + 1; cls = False
                while k < n:
                    ch = s[k]
                    if ch == '\\': k += 2; continue
                    if ch == '[': cls = True
                    elif ch == ']': cls = False
                    elif ch == '/' and not cls: break
                    elif ch == '\n': break
                    k += 1
                k += 1
                while k < n and (s[k].isalnum()): k += 1
                out.append(s[i:k]); i = k; continue
        out.append(c); i += 1
    r = ''.join(out)
    return re.sub(r'\n[ \t]*(?=\n)', '', r)  # boş kalan satırlar

def strip_css(s): return re.sub(r'/\*.*?\*/', '', s, flags=re.S)
def strip_html(s): return re.sub(r'<!--(?!PWA-->|INLINE-->).*?-->', '', s, flags=re.S)
