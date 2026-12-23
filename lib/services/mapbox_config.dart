/// Public Mapbox token (pk.*), given at build time:
///   --dart-define=MAPBOX_ACCESS_TOKEN=pk...
/// It is never written in the code: the repository is public.
const mapboxToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
