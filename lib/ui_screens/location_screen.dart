import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:trasport_dept/utils/global_colors.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}



class _LocationScreenState extends State<LocationScreen> {
  Position? mCurrentPosition;
  StreamSubscription<Position>? _stream;
  double pointLatitude = 17.486686343076098; // KP
  double pointLongitude = 78.40592091020663;
   double distanceInKm =0;

  //17.486686343076098, 78.40592091020663
  void geoLocatorCheckPermissions() async {
    bool isLocationEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isLocationEnabled) {
      return Future.error("Location services are disabled");
    }
    LocationPermission locationPermission = await Geolocator.checkPermission();
    if (locationPermission == LocationPermission.denied) {
      locationPermission = await Geolocator.requestPermission();
      if (locationPermission == LocationPermission.denied) {
        return Future.error("Location permissions are denied");
      }
      if (locationPermission == LocationPermission.deniedForever) {
        return Future.error("Location permissions are permanently denied");
      }
    }
        /*  LocationSettings locationSettings = LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 100,
        );
         Position position =
          await Geolocator.getCurrentPosition(locationSettings: locationSettings);
      print(position);
      setState() {
        print(position.latitude);
        print(position.longitude);
      }*/
    _stream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) {
          mCurrentPosition = pos;
          setState(() {
            double distanceInMeters = Geolocator.distanceBetween(
              pointLatitude,
              pointLongitude,
              pos.latitude,
              pos.longitude,
            );
            distanceInKm = distanceInMeters / 1000;
            distanceInKm = double.parse(distanceInKm.toStringAsFixed(2));
            print(distanceInKm);
          });
          print('${pos.latitude}, ${pos.longitude}');

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primarySwatch,
        title: const Text("Location",style: TextStyle(color: Colors.white),),
        centerTitle: true,
        leading: GestureDetector(
            onTap: (){Navigator.pop(context);},
            child: Icon(Icons.arrow_back,color: Colors.white,)
        ),
      ),
      body: Container(
        child: Center(
          child:
              Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(mCurrentPosition != null ?
                    "${mCurrentPosition!.latitude}"+"  "+
                        "${mCurrentPosition!.longitude}"+"\n  Distance: $distanceInKm"
                    :"Locaiton",style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.black,
                    )),
                    const SizedBox(height: 10,),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: Colors.white24
                      ),
                        onPressed: () async {
                          geoLocatorCheckPermissions();
                        },
                        child: Text("Fetch Location",style: TextStyle(color: Colors.white),)
                    )
                  ]
              ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _stream?.cancel();
    super.dispose();
  }
}
