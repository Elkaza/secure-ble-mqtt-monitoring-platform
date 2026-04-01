#!/bin/python3

import pydbus
from gi.repository import GLib
import datetime
import time
import paho.mqtt.client as mqtt
import signal

bluez_service = 'org.bluez'
adapter_path = '/org/bluez/hci0'
device_name = 'Sensor Node (polzert)'
temperature_uuid = '00002a6e-0000-1000-8000-00805f9b34fb'
humidity_uuid = '00002a6f-0000-1000-8000-00805f9b34fb'


def connect_to_mqtt():
    client = mqtt.Client(mqtt.CallbackAPIVersion.VERSION2)
    def on_log(client, userdata, level, buf):
      print("log: ",buf)
    client.on_log=on_log
    client.tls_set('/run/secrets/iotgw2_ca_crt', '/run/secrets/iotgw2_ble_client_crt', '/run/secrets/iotgw2_ble_client_key')
    client.connect('mosquitto', 8883, 60)
    client.loop_start()
    return client

def find_device(device_name, adapter, mngr):
    adapter.StartDiscovery()
    time.sleep(0.1)
    objects = mngr.GetManagedObjects()
    adapter.StopDiscovery()
    for path, interfaces in objects.items():
      if "org.bluez.Device1" in interfaces:
        d = interfaces["org.bluez.Device1"]
        if 'Name' in d and d['Name'] == device_name:
            return path
    return None

def get_characteristic_path(dev_path, uuid, mngr):
    mng_objs = mngr.GetManagedObjects()
    for path in mng_objs:
        if 'org.bluez.GattCharacteristic1' in mng_objs[path]:
            chr_uuid = mng_objs[path].get('org.bluez.GattCharacteristic1', {}).get('UUID')
            if path.startswith(dev_path) and chr_uuid == uuid:
                return path
    return None

def get_temperature_change_handler(mqtt_client):
    def temperature_change_handler(iface, prop_changed, prop_removed, mqtt_client=mqtt_client):
        if 'Value' in prop_changed:
            temp = ((prop_changed['Value'][1] << 8) | prop_changed['Value'][0]) / 100.0
            cur = int(time.time())
            print(f"Topic: /sensors/1/temperature, Time: {cur} Temperature: {temp}C")
            data = {'time': cur, 'value': temp}
            mqtt_client.publish("/sensors/1/temperature", f'{data}')
    return temperature_change_handler

def get_humidity_change_handler(mqtt_client):
    def humidity_change_handler(iface, prop_changed, prop_removed, mqtt_client=mqtt_client):
        if 'Value' in prop_changed:
            humidity = ((prop_changed['Value'][1] << 8) | prop_changed['Value'][0]) / 100.0
            cur = int(time.time())
            print(f"Topic: /sensors/1/humidity, Time: {cur} Humidity: {humidity}%")
            data = {'time': cur, 'value': humidity}
            mqtt_client.publish("/sensors/1/humidity", f'{data}')
    return humidity_change_handler

def main():
    print('Connecting to MQTT server')
    mqtt_client = connect_to_mqtt()
    print('MQTT server connected')

    bus = pydbus.SystemBus()
    mngr = bus.get('org.bluez', '/')
    adapter = bus.get('org.bluez', adapter_path)
    device_path = None
    print('Scanning', end='')
    while device_path is None:
        print('.', end='')
        device_path = find_device(device_name, adapter, mngr)
        time.sleep(2)
    print('')

    print(f'Device {device_name} found at path {device_path}.')

    device = bus.get('org.bluez', device_path)
    device.Connect()

    print(f'Searching for characteristics', end='')
    while True:
        print('.', end='')
        char_path = get_characteristic_path(device._path, temperature_uuid, mngr)
        temperature = bus.get(bluez_service, char_path)
        char_path = get_characteristic_path(device._path, humidity_uuid, mngr)
        humidity = bus.get(bluez_service, char_path)
        if callable(getattr(temperature, "ReadValue", None)) and callable(getattr(humidity, "ReadValue", None)):
            break
        time.sleep(2)
    print('')

    print(f'Registring callbacks.')
    mainloop = GLib.MainLoop()
    temperature.onPropertiesChanged = get_temperature_change_handler(mqtt_client)
    temperature.StartNotify()
    humidity.onPropertiesChanged = get_humidity_change_handler(mqtt_client)
    humidity.StartNotify()

    print(f'Entering main loop.')
    try:
        mainloop.run()
    except KeyboardInterrupt:
        print('Keyboard interrupt received.')
        temperature.StopNotify()
        humidity.StopNotify()
        device.Disconnect()
        mqtt_client.disconnect()

if __name__ == '__main__':
    main()

