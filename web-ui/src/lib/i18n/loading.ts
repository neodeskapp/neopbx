/**
 * "Loading the console" in every language the console ships: the screen
 * reader hears it while the console starts, before its strings have
 * loaded (#635). The language is the one saved in this browser, else the
 * browser's own. tests/unit/i18n-loading.test.ts keeps the texts equal to
 * shell.loading_console in the language files.
 */
export const LOADING_CONSOLE: Readonly<Record<string, string>> = {
	ar: 'جارٍ تحميل وحدة التحكم',
	cs: 'Načítání konzole',
	da: 'Indlæser konsollen',
	de: 'Die Konsole wird geladen',
	en: 'Loading the console',
	es: 'Cargando la consola',
	fi: 'Ladataan konsolia',
	fr: 'Chargement de la console',
	hi: 'कंसोल लोड हो रहा है',
	hu: 'A konzol betöltése',
	id: 'Memuat konsol',
	it: 'Caricamento della console',
	ja: 'コンソールを読み込んでいます',
	ko: '콘솔을 불러오는 중',
	nb: 'Laster inn konsollen',
	nl: 'De console wordt geladen',
	pl: 'Wczytywanie konsoli',
	pt: 'A carregar a consola',
	ro: 'Se încarcă consola',
	sv: 'Läser in konsolen',
	th: 'กำลังโหลดคอนโซล',
	tr: 'Konsol yükleniyor',
	uk: 'Завантаження консолі',
	vi: 'Đang tải bảng điều khiển',
	'zh-TW': '正在載入主控台',
	zh: '正在加载控制台'
};

/**
 * shell.rate_limited in every language: the server refused the start for
 * its rate limit (429), and its strings may be refused too (#802). The
 * same test keeps these equal to the language files.
 */
export const RATE_LIMITED: Readonly<Record<string, string>> = {
	ar: 'يرفض الخادم الطلبات لحظة: وصل منه عدد كبير جدًا من حسابك. المحاولة التالية بعد {seconds} ث.',
	cs: 'Server na chvíli odmítá požadavky: z tvého účtu jich přišlo příliš mnoho. Další pokus za {seconds} s.',
	da: 'Serveren afviser forespørgsler et øjeblik: der kom for mange fra din konto. Næste forsøg om {seconds} s.',
	de: 'Der Server lehnt Anfragen kurz ab: Von deinem Konto kamen zu viele. Nächster Versuch in {seconds} s.',
	en: 'The server refuses requests for a moment: too many came from your account. Next try in {seconds} s.',
	es: 'El servidor rechaza solicitudes por un momento: llegaron demasiadas desde tu cuenta. Próximo intento en {seconds} s.',
	fi: 'Palvelin hylkää pyyntöjä hetken: tililtäsi tuli liian monta. Seuraava yritys {seconds} s kuluttua.',
	fr: 'Le serveur refuse les requêtes un moment : trop sont venues de votre compte. Prochain essai dans {seconds} s.',
	hi: 'सर्वर कुछ देर के लिए अनुरोध अस्वीकार कर रहा है: आपके खाते से बहुत अधिक आए। अगला प्रयास {seconds} से. में।',
	hu: 'A szerver egy ideig elutasítja a kéréseket: túl sok érkezett a fiókodból. Következő próba {seconds} mp múlva.',
	id: 'Server menolak permintaan sebentar: terlalu banyak datang dari akun Anda. Coba lagi dalam {seconds} dtk.',
	it: 'Il server rifiuta le richieste per un momento: dal tuo account ne sono arrivate troppe. Prossimo tentativo tra {seconds} s.',
	ja: 'サーバーがしばらくリクエストを拒否しています。あなたのアカウントからのリクエストが多すぎました。{seconds} 秒後にもう一度試します。',
	ko: '서버가 잠시 요청을 거부하고 있습니다. 계정에서 요청이 너무 많이 왔습니다. {seconds}초 후 다시 시도합니다.',
	nb: 'Serveren avviser forespørsler en liten stund: det kom for mange fra kontoen din. Neste forsøk om {seconds} s.',
	nl: 'De server weigert even verzoeken: er kwamen er te veel van je account. Volgende poging over {seconds} s.',
	pl: 'Serwer chwilowo odrzuca żądania: z twojego konta przyszło ich za dużo. Kolejna próba za {seconds} s.',
	pt: 'O servidor recusa pedidos por um momento: chegaram demasiados da sua conta. Nova tentativa dentro de {seconds} s.',
	ro: 'Serverul refuză cererile pentru moment: au venit prea multe din contul tău. Următoarea încercare în {seconds} s.',
	sv: 'Servern avvisar förfrågningar en stund: det kom för många från ditt konto. Nästa försök om {seconds} s.',
	th: 'เซิร์ฟเวอร์ปฏิเสธคำขอชั่วครู่ เนื่องจากบัญชีของคุณส่งคำขอมากเกินไป จะลองอีกครั้งใน {seconds} วินาที',
	tr: 'Sunucu istekleri kısa bir süre reddediyor: hesabınızdan çok fazla istek geldi. Sonraki deneme {seconds} sn sonra.',
	uk: 'Сервер на хвилину відхиляє запити: з вашого облікового запису їх надійшло забагато. Наступна спроба через {seconds} с.',
	vi: 'Máy chủ tạm thời từ chối yêu cầu: có quá nhiều yêu cầu từ tài khoản của bạn. Thử lại sau {seconds} giây.',
	'zh-TW': '伺服器暫時拒絕要求：來自你帳戶的要求過多。{seconds} 秒後再次嘗試。',
	zh: '服务器暂时拒绝请求：来自你账户的请求过多。{seconds} 秒后再次尝试。'
};

/** The text in the saved language, else the first of the browser's languages the console has, else English */
export function loadingConsoleText(saved: string | null, browser: readonly string[]): string {
	return pick(LOADING_CONSOLE, saved, browser) ?? 'Loading the console';
}

/** The server refuses the start for a moment, with the seconds to wait, in the language loadingConsoleText picks */
export function rateLimitedText(saved: string | null, browser: readonly string[], seconds: number): string {
	return (pick(RATE_LIMITED, saved, browser) ?? '').replace('{seconds}', String(seconds));
}

function pick(
	table: Readonly<Record<string, string>>,
	saved: string | null,
	browser: readonly string[]
): string | null {
	for (const tag of [saved ?? '', ...browser]) {
		const text = textFor(table, tag);
		if (text) return text;
	}
	return table.en ?? null;
}

/** The text of a language tag: zh-TW for traditional Chinese, else the tag or its first part */
function textFor(table: Readonly<Record<string, string>>, tag: string): string | null {
	const t = tag.trim().toLowerCase().replace('_', '-');
	if (!t) return null;
	const codes = /^zh-(tw|hk|mo|hant)/.test(t) ? ['zh-TW'] : [t, t.split('-')[0] ?? t];
	for (const code of codes) if (Object.hasOwn(table, code)) return table[code] ?? null;
	return null;
}
