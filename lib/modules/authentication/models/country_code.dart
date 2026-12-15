/// A country in the phone-number picker.
class CountryCode {
  const new({
    required this.name,
    required this.flag,
    required this.dialCode,
    required this.digits,
  });

  final String name;
  final String flag;

  /// Without the plus sign, e.g. `91`.
  final String dialCode;

  /// Length of the national number, without the country code.
  final int digits;

    static const unitedStates = CountryCode(
    name: 'United States',
    flag: '🇺🇸',
    dialCode: '1',
    digits: 10,
  );

  static const List<CountryCode> all = [
    unitedStates,
    CountryCode(name: 'Canada', flag: '🇨🇦', dialCode: '1', digits: 10),
    CountryCode(name: 'India', flag: '🇮🇳', dialCode: '91', digits: 10),
    CountryCode(
      name: 'United Kingdom',
      flag: '🇬🇧',
      dialCode: '44',
      digits: 10,
    ),
    CountryCode(
      name: 'United Arab Emirates',
      flag: '🇦🇪',
      dialCode: '971',
      digits: 9,
    ),
    CountryCode(name: 'Australia', flag: '🇦🇺', dialCode: '61', digits: 9),
  ];
  bool isValid(String nationalNumber) =>
      nationalNumber.length == digits &&
      RegExp(r'^\d+$').hasMatch(nationalNumber);

  /// International format sent to the API, e.g. `+919876543210`.
  String e164(String nationalNumber) => '+$dialCode$nationalNumber';
}
