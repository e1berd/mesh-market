import 'package:hopline/bridge/api/model.dart';

const emptySnapshot = Snapshot(
  me: Identity(id: 'me', name: 'Pixel 9', kind: .phone),
  devices: [],
  nearby: [],
  pairRequests: [],
  invites: [],
  transfers: [],
);

const busySnapshot = Snapshot(
  me: Identity(id: 'me', name: 'Pixel 9', kind: .phone),
  devices: [
    Device(
      id: 'a',
      name: 'Рабочий ноутбук',
      kind: .computer,
      online: true,
      nearby: true,
      trusted: true,
    ),
    Device(
      id: 'b',
      name: 'Старый телефон',
      kind: .phone,
      online: false,
      nearby: false,
      trusted: false,
    ),
  ],
  nearby: [
    NearbyDevice(
      id: 'c',
      name: 'Домашний ПК',
      code: 'QY4G-MDVB-H3C5',
      kind: .computer,
      requested: false,
    ),
  ],
  pairRequests: [],
  invites: [
    Invite(
      id: 'i',
      deviceId: 'a',
      sender: 'Рабочий ноутбук',
      fileCount: 3,
      fileNames: ['отпуск.jpg', 'b', 'c'],
      totalBytes: 48000000,
    ),
  ],
  transfers: [
    Transfer(
      id: '1',
      direction: .outgoing,
      state: .transferring,
      peer: 'Рабочий ноутбук',
      fileNames: ['фильм.mkv'],
      totalBytes: 2000000000,
      doneBytes: 1240000000,
      updatedAtMs: 0,
      savedPaths: [],
    ),
    Transfer(
      id: '2',
      direction: .incoming,
      state: .completed,
      peer: 'Рабочий ноутбук',
      fileNames: ['смета.pdf'],
      totalBytes: 200000,
      doneBytes: 200000,
      updatedAtMs: 0,
      savedPaths: ['/x'],
    ),
    Transfer(
      id: '3',
      direction: .outgoing,
      state: .declined,
      peer: 'Старый телефон',
      fileNames: ['a.txt', 'b.txt'],
      totalBytes: 20,
      doneBytes: 0,
      updatedAtMs: 0,
      savedPaths: [],
    ),
  ],
);
