import 'package:equatable/equatable.dart';
import 'package:x3vpn/data/models/api_models.dart';

class VpnLocation extends Equatable {
  final Country country;
  final int? totalServer;
  final bool isFastestServer;

  const VpnLocation({
    required this.country,
    this.totalServer,
    this.isFastestServer = false,
  });

  // Convenience getters to maintain backward compatibility
  String get name => country.name;
  String get flag => country.flag;
  String get serverId => country.idCountry;
  String get iso2 => country.iso2;

  @override
  List<Object> get props => [country, totalServer ?? 0, isFastestServer];

  // Factory constructor for fastest server
  factory VpnLocation.fastest(Country firstCountry) => VpnLocation(
        country: Country(
          idCountry: firstCountry.idCountry,
          name: 'Fastest Server',
          flag: '⚡',
          iso2: firstCountry.iso2,
        ),
        totalServer: 0,
        isFastestServer: true,
      );

  // Factory constructor from Country
  factory VpnLocation.fromCountry(Country country, {int? totalServer}) =>
      VpnLocation(
        country: country,
        totalServer: totalServer ?? country.totalServer,
      );

  // Legacy factory for backward compatibility
  factory VpnLocation.initial() => VpnLocation(
        country: const Country(
          idCountry: '0',
          name: 'Fastest Server',
          flag: '⚡',
          iso2: '',
        ),
        totalServer: 0,
        isFastestServer: true,
      );
}
