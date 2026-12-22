/// Texts of `ClientFeeScreen`. Pass your own to change the wording or to add a
/// language.
class ClientFeeStrings {
  final String title;

  /// Shown above the amounts, hidden when empty.
  final String notice;
  final String amount;
  final String discount;
  final String fee;
  final String total;
  final String accept;
  final String pay;
  final String cancel;

  const ClientFeeStrings({
    this.title = 'Payment confirmation',
    this.notice =
        'The payment is not completed yet. Please check the amount and '
            'accept the fee to continue.',
    this.amount = 'Amount due',
    this.discount = 'Discount',
    this.fee = 'Payment fee',
    this.total = 'Total amount due',
    this.accept = 'I accept the fees',
    this.pay = 'Pay',
    this.cancel = 'Cancel',
  });

  // The same wording as on the Flitt payment page.
  static const _translations = <String, ClientFeeStrings>{
    'az': ClientFeeStrings(
      title: 'Komissiya',
      notice: '',
      amount: 'Cəmi',
      discount: 'Endirim',
      fee: 'Komissiya',
      total: 'Ümumi',
      accept: 'Komissiyanı qəbul edirəm',
      pay: 'Ödə',
      cancel: 'Ləğv edin',
    ),
    'cs': ClientFeeStrings(
      title: 'Poplatek',
      notice: '',
      amount: 'Celkem',
      discount: 'Sleva',
      fee: 'Poplatek',
      total: 'Celkem',
      accept: 'Souhlasím s poplatky',
      pay: 'Zaplatit',
      cancel: 'Zrušit',
    ),
    'da': ClientFeeStrings(
      title: 'Provisionsbetaling',
      notice: '',
      amount: 'Skyldigt beløb',
      discount: 'Rabat',
      fee: 'Provisionsbetaling',
      total: 'Det samlede beløb, der skal betales',
      accept: 'Jeg accepterer gebyrerne',
      pay: 'Betale',
      cancel: 'Annuller',
    ),
    'de': ClientFeeStrings(
      title: 'Zahlungsgebühr',
      notice: '',
      amount: 'Zur Zahlung',
      discount: 'Rabatt',
      fee: 'Zahlungsgebühr',
      total: 'Zur Zahlung',
      accept: 'Ich akzeptiere die Gebühren',
      pay: 'Zahlen',
      cancel: 'Abbrechen',
    ),
    'es': ClientFeeStrings(
      title: 'Monto de la comisión',
      notice: '',
      amount: 'Monto total',
      discount: 'Descuento',
      fee: 'Monto de la comisión',
      total: 'Monto total',
      accept: 'Acepto las comisiones',
      pay: 'Pagar',
      cancel: 'Cancelar',
    ),
    'fi': ClientFeeStrings(
      title: 'Käsittelykulut',
      notice: '',
      amount: 'Maksun eräpäivä',
      discount: 'Alennus',
      fee: 'Käsittelykulut',
      total: 'Kokonaissumman maksun eräpäivä',
      accept: 'Hyväksyn palvelumaksut',
      pay: 'Maksaa',
      cancel: 'Peru',
    ),
    'fr': ClientFeeStrings(
      title: 'Commission',
      notice: '',
      amount: 'Montant total',
      discount: 'Remise',
      fee: 'Commission',
      total: 'Montant total',
      accept: 'J’accepte les frais',
      pay: 'Payer',
      cancel: 'Annuler',
    ),
    'hu': ClientFeeStrings(
      title: 'Jutalék összege',
      notice: '',
      amount: 'Teljes összeg',
      discount: 'Kedvezmény',
      fee: 'Jutalék összege',
      total: 'Teljes összeg',
      accept: 'Elfogadom a díjakat',
      pay: 'Fizetni',
      cancel: 'Mégse',
    ),
    'it': ClientFeeStrings(
      title: 'Commissione di pagamento',
      notice: '',
      amount: 'Importo totale',
      discount: 'Sconto',
      fee: 'Commissione di pagamento',
      total: 'Importo totale',
      accept: 'Accetto le commissioni',
      pay: 'Pagare',
      cancel: 'Annulla',
    ),
    'ka': ClientFeeStrings(
      title: 'საკომისიო',
      notice:
          'გადახდა ჯერ არ დასრულებულა. გთხოვთ, შეამოწმოთ თანხა და დაეთანხმოთ '
          'საკომისიოს.',
      amount: 'თანხა',
      discount: 'ფასდაკლება',
      fee: 'საკომისიო',
      total: 'სრული თანხა',
      accept: 'ვეთანხმები საკომისიოს',
      pay: 'გადახდა',
      cancel: 'გაუქმება',
    ),
    'ko': ClientFeeStrings(
      title: '수수료',
      notice: '',
      amount: '합계',
      discount: '할인',
      fee: '수수료',
      total: '합계',
      accept: '수수료에 동의합니다',
      pay: '지불합니다',
      cancel: '취소',
    ),
    'lv': ClientFeeStrings(
      title: 'Maksājuma maksa',
      notice: '',
      amount: 'Kopā',
      discount: 'Atlaide',
      fee: 'Maksājuma maksa',
      total: 'Kopā',
      accept: 'Es piekrītu komisijas maksai',
      pay: 'Apmaksāt',
      cancel: 'Atcelt',
    ),
    'nl': ClientFeeStrings(
      title: 'Betalingskosten',
      notice: '',
      amount: 'Totaal',
      discount: 'Korting',
      fee: 'Betalingskosten',
      total: 'Totaal bedrag',
      accept: 'Ik accepteer de kosten',
      pay: 'Betalen',
      cancel: 'Annuleren',
    ),
    'pl': ClientFeeStrings(
      title: 'Opłata za płatność',
      notice: '',
      amount: 'Kwota całkowita',
      discount: 'Rabat',
      fee: 'Opłata za płatność',
      total: 'Kwota całkowita',
      accept: 'Akceptuję opłaty',
      pay: 'Zapłac',
      cancel: 'Anuluj',
    ),
    'ro': ClientFeeStrings(
      title: 'Taxă de plată',
      notice: '',
      amount: 'Sumă totală',
      discount: 'Reducere',
      fee: 'Taxă de plată',
      total: 'Suma totală',
      accept: 'Accept comisioanele',
      pay: 'Plătiți',
      cancel: 'Anulați',
    ),
    'ru': ClientFeeStrings(
      title: 'Подтверждение оплаты',
      notice: 'Оплата ещё не завершена. Проверьте сумму и примите комиссию, '
          'чтобы продолжить.',
      amount: 'К оплате',
      discount: 'Скидка',
      fee: 'С учетом комиссии',
      total: 'Сумма к оплате',
      accept: 'Я принимаю комиссию',
      pay: 'Оплатить',
      cancel: 'Отменить',
    ),
    'sk': ClientFeeStrings(
      title: 'Poplatok',
      notice: '',
      amount: 'Celkom',
      discount: 'Zľava',
      fee: 'Poplatok',
      total: 'Celkom',
      accept: 'Súhlasím s poplatkami',
      pay: 'Zaplatiť',
      cancel: 'Zrušiť',
    ),
    'uk': ClientFeeStrings(
      title: 'Підтвердження оплати',
      notice: 'Оплату ще не завершено. Перевірте суму та прийміть комісію, щоб '
          'продовжити.',
      amount: 'До сплати',
      discount: 'Знижка',
      fee: 'З урахуванням комісії',
      total: 'Сума до сплати',
      accept: 'Я приймаю комісію',
      pay: 'Сплатити',
      cancel: 'Відмінити',
    ),
    'uz': ClientFeeStrings(
      title: 'To’lov komissiyasi',
      notice: '',
      amount: 'To’lanishi kerak bo’lgan summa',
      discount: 'Chegirma',
      fee: 'To’lov komissiyasi',
      total: 'Jami to’lanishi kerak bo’lgan summa',
      accept: 'Komissiyani qabul qilaman',
      pay: 'To’lash',
      cancel: 'Bekor qilish',
    ),
    'zh': ClientFeeStrings(
      title: '佣金',
      notice: '',
      amount: '应付金额',
      discount: '折扣',
      fee: '佣金',
      total: '应付总额',
      accept: '我接受手续费',
      pay: '支付',
      cancel: '取消',
    ),
  };

  /// Languages with a translation.
  static List<String> get supportedLanguages => ['en', ..._translations.keys];

  /// Texts for [languageCode], English when there is no translation.
  static ClientFeeStrings forLanguage(String? languageCode) =>
      _translations[languageCode] ?? const ClientFeeStrings();
}
