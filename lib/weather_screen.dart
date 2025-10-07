import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:weather_app/additional_info.dart';
import 'package:weather_app/secrets.dart';
import 'hourly_forecast.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart' ;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  Future<Map<String, dynamic>> getCurrentWeather() async {
    try {
      String cityName = 'Australia';
      final res = await http.get(
        Uri.parse(
            'https://api.openweathermap.org/data/2.5/forecast?q=$cityName&APPID=$apikey'),
      );
      final data = jsonDecode(res.body);

      if (data['cod'] != '200') {
        throw 'An unexpected error';
      }

      return data; // ✅ Return data instead of calling setState
    } catch (e) {
      throw e.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Weather App',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: () {
            setState(() {}); // ✅ Refresh by rebuilding FutureBuilder
          }, icon: const Icon(Icons.refresh))
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: getCurrentWeather(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator.adaptive (),
            );
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final data = snapshot.data!;
          final currentWeatherData = data['list'][0];
          final currentTemp = currentWeatherData['main']['temp'] ;
          final currentSky = currentWeatherData['weather'][0]['main'] ;
          final currentPressure = currentWeatherData['main']['pressure'] ;
          final currentWindSpeed = currentWeatherData['wind']['speed'] ;
          final currentHumidity = currentWeatherData['main']['humidity'] ;
          

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Card(
                      elevation: 100,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                Text(
                                  '$currentTemp K',
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                 Icon(
                                 currentSky=='Clouds' ||currentSky=='Rain' ? Icons.cloud : Icons.wb_sunny ,
                                  size: 64,
                                ),
                                const SizedBox(height: 16),
                                 Text(
                                  currentSky,
                                  style: TextStyle(
                                    fontSize: 30,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Weather Forecast',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  // SingleChildScrollView(
                  //   scrollDirection: Axis.horizontal,
                  //   child: Row(
                  //     children: const [
                  //       MyWidget(
                  //         icon: Icons.wb_sunny,
                  //         time: '09:00',
                  //         value: '333.12',
                  //       ),
                  //       MyWidget(
                  //         icon: Icons.cloud,
                  //         time: '10:00',
                  //         value: '323.92',
                  //       ),
                  //       MyWidget(
                  //         icon: WeatherIcons.rain,
                  //         time: '11:00',
                  //         value: '353.14',
                  //       ),
                  //       MyWidget(
                  //         icon: Icons.cloud,
                  //         time: '12:00',
                  //         value: '345.12',
                  //       ),
                  //       MyWidget(
                  //         icon: Icons.wb_sunny,
                  //         time: '13:00',
                  //         value: '332.12',
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount:5 ,
                      itemBuilder: (context,index) {
                        final hourlyForecast = data['list'][index+1];
                        final hourlySky = data['list'][index+1]['weather'][0]['main'] ;
                        final hourlyTemp = hourlyForecast['main']['temp'].toString();
                        final time  = DateTime.parse(hourlyForecast['dt_txt']);                         return HourlyForecastItem(
                          time : DateFormat.j().format(time) ,
                          value : hourlyTemp ,
                          icon : hourlySky == 'Clouds' || hourlySky == 'Rain' ? Icons.cloud : Icons.sunny ,
                         );
                      } ,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'Additional Information',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      AddInfo(
                        icon: Icons.water_drop,
                        label: 'Humidity',
                        value: currentHumidity.toString(),
                      ),
                      AddInfo(
                        icon: Icons.air,
                        label: 'Wind Speed',
                        value: currentWindSpeed.toString(),
                      ),
                      AddInfo(
                        icon: Icons.speed,
                        label: 'Pressure',
                        value: currentPressure.toString(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
