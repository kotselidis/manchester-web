# Manchester since 1650, in the browser

[Manchester since 1650](https://github.com/kotselidis/manchester) is a film and a drive through 370 years of the city of Manchester, drawn from old maps and laser measurements. This version runs in the browser alone: the TornadoVM kernels run on your graphics card through WebGPU, and the rest of the Java runs as JavaScript.

**Open it: https://kotselidis.net/manchester-web/**

You need a browser with WebGPU, such as a current Chrome, and a computer with several gigabytes of free memory. Phones and small computers do not have enough.

## What is different

- The maps and the measured heights come with the page: 184 MB to download. Then your computer needs a while to build the city, about 20 seconds on a fast one.
- Everything else is the same: the film with its narrator and music, driving, flying, the window into another time, and the stories.

## Build it

With JDK 25:

```bash
./mvnw package
```

The site is then in `target/site`. Serve it from localhost or with `https`. TornadoVM is needed only if a kernel changes. The project was converted with [demo-to-go](https://github.com/kotselidis/demo-to-go).

## Maps, photos and other sources

They are the same as in the original, with the same licenses. **Credits** in the page lists them, and so does the [README of the original](https://github.com/kotselidis/manchester#data).
