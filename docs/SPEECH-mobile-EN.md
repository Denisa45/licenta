# SignLearn – speech for the Mobile System Applications presentation (English)

For the deck `prezentare-mobile.pptx` (15 slides, English version). About 9–10 minutes
at a calm pace: roughly 35–45 seconds per slide. Sentences are short on purpose, so
they are easy to say out loud. Words in **bold** are the ones to stress.

If you present together with Razvan, say "we" instead of "I", and a natural split is
slides 1–7 (the app and how it works) and 8–15 (lessons, results, next steps).

---

## Slide 1 – Title

Good afternoon. My name is Denisa Berzava, and today I am presenting **SignLearn**,
or in Romanian, "Mână în mână" – "hand in hand".

SignLearn is a **mobile app for learning sign language**. It is part of my bachelor
thesis. The app teaches you signs step by step, and then it uses the **tablet camera**
to check if you made the sign correctly – directly on the device.

Since the last presentation, the app is **complete**: it has its own server, quizzes,
progress tracking, and also signs with motion.

*(Transition)* Let me start with why I built it.

## Slide 2 – Why a sign language app

Today, if you want to learn sign language, you mostly watch **videos**. The problem is
that a video cannot tell you if **you** are doing the sign right. Without a teacher next
to you, you simply don't know. And there are very few materials in **Romanian**.

So the goal of SignLearn is simple: short lessons, from numbers to signs with motion,
and **automatic feedback** from the camera, in real time. Your progress is saved on our
own server, the interface is in Romanian and English, and the recognition itself
**works without internet**.

## Slide 3 – Five modules, all implemented

The app has five modules, and all five are working.

- **My path** – 31 lessons in 4 units. You unlock the next lesson when you finish the current one.
- **Practice** – the front camera recognises static signs and signs with motion, in real time.
- **Quiz** – a few questions at the end of every lesson.
- **Progress** – finished lessons, quiz scores, attempts and success rate.
- **Account** – email and password, and you stay logged in thanks to a JWT token.

Every lesson has four steps: **learn, try it with the camera, quiz, done**.

## Slide 4 – System architecture

Here is the architecture. On the left is the **Flutter app**. It has clear layers: the
screens, then the camera and MediaPipe, then my two classifiers written in Dart, and
at the bottom the services, which talk to the server through one **ApiClient**.

The app talks to **my own server**, written in **FastAPI** with a **PostgreSQL**
database, over HTTPS and JSON. The server is **deployed in the cloud**, on Render. At the beginning I used Firebase, but I replaced it:
now I have full control over the data and no cost per read.

On the tablet I only keep a few things locally: the login token, the chosen language,
and the machine learning models. The models are trained **offline**, in Python, and
shipped inside the app as JSON files.

## Slide 5 – Technologies used

The main technologies:

- **Flutter and Dart** for the user interface – one codebase, compiled to native code.
- The **camera** package and **hand_landmarker**, which runs Google's **MediaPipe** on the device and finds 21 points on the hand.
- **FastAPI and PostgreSQL** for the backend, packaged with **Docker** and **deployed in the cloud**: the server on **Render**, the database on **Neon**.
- **TensorFlow and Keras** to train the models.
- Some **native Android** code: CameraX and JNI, so MediaPipe can be called from the app.
- And I test everything on a real device: a **Samsung Galaxy Tab S9 FE+** with Android 16.

## Slide 6 – The data model in PostgreSQL

This is the main table, **signs**. Each sign has a name, a unit, an order, and a
description in Romanian and English.

Three fields are important:
- **robot_pose** – which fingers are up, as zeros and ones. The app uses it to draw the hand.
- **shape** – the label the model uses to check the sign. For example, the letter V has the same hand shape as the number 2.
- **letters** – for words, the list of letters, so a word is checked letter by letter.
- And **motion** tells the app if it is a sign with movement.

On the right are the other tables: users, progress and practice sessions.
All of them are protected: you need a JWT token to access them.

## Slide 7 – How the app recognises a sign

This is the most important part. It happens in five steps.

1. The camera gives a **video frame**.
2. MediaPipe finds **21 points** on the hand – x, y and z for each one.
3. I **normalise** these points: the wrist becomes the origin, and I scale by the size of the hand. So it doesn't matter how close you are to the camera.
4. That gives **63 numbers**, which go into my **neural network**.
5. The result is a sign and a **confidence**. If the confidence is too low, you try again.

And the key point: **everything runs on the tablet**. The frames never leave the
device – the server only receives the result. I wrote the inference myself in Dart,
and at startup a self-test checks that it gives the same results as Keras.

## Slide 8 – Unit 1: numbers 1 to 5

The first unit teaches the numbers from 1 to 5. Here you can see which fingers are
raised for each number.

An interesting detail: **2 and 3** differ only by the **thumb**. That is exactly where
the model made the most mistakes, and I will come back to this on the results slide.

## Slide 9 – 31 lessons in 4 units

In total there are **31 lessons in 4 units**:

- **Numbers** – five lessons.
- **Letters** – L, A, V, B and D. Some of them have the same shape as a number, so they reuse the same model label.
- **Words** – short Romanian words like DA or VLAD, checked **letter by letter**.
- And **signs with motion** – 15 lessons, like *hello*, *thank you*, *mother*, *water*. I chose them from the Romanian sign language dictionary pesemne.ro.

## Slide 10 – Static signs: from 51% to 89%

Now the results. For static signs, I compared a **Random Forest** and a **neural
network**, over three training runs.

It is important how I tested: always on a whole recording session – I call it a
**take** – that the model had **never seen** in training.

In the first run, the network had only **51%**. The big improvement did **not** come from
a better model – it came from **cleaning the data**. I wrote a script that finds bad
takes, and I re-recorded the signs 3, 4 and 5. In the third run the network reached
**88.7%**.

## Slide 11 – Signs with motion: GRU wins

For signs with motion, one frame is not enough. The user presses start, there is a
3-2-1 countdown, and then the app records **2 seconds** – 30 frames.

I compared three methods, tested on a **recording day the model had never seen**:
- **DTW**, which needs no training, but only reached **63%** and is slow.
- An **LSTM** network: **83%**.
- And a **GRU** network: **87.8%**, with fewer parameters than the LSTM.

So the **GRU** is the one in the app, and it also runs directly in Dart.

## Slide 12 – What works now

So, what works today? The **whole flow**:
creating an account and logging in, the learning path with lessons and quizzes,
practice with both kinds of signs, and the progress statistics – in two languages,
with a light and a dark theme.

The app runs as a **release APK** on a real tablet. The server is **already deployed in
the cloud** – on Render, with the database on Neon – so the app works anywhere with
internet, **without my laptop**. And the server has **9 automated tests**.

## Slide 13 – Challenges and how I solved them

Of course, there were problems along the way. Here are five real ones:

- **Firebase** cost money for every read and gave me little control. I replaced it with my own server – and because the screens only talk to the services, the UI did not change at all.
- The **camera and MediaPipe drain the battery**. Now the camera only runs on the visible tab and stops in the background.
- **Confused signs**, like 2 and 3. I fixed this by analysing the data and re-recording.
- **TensorFlow Lite** was hard to integrate. So I exported the weights to JSON and wrote the inference in Dart.
- And in the **release build**, a code-shrinking tool, R8, removed methods the plugins needed. I turned it off for now.

## Slide 14 – Next steps

What comes next:

- The server is **already in the cloud**. The next step is to keep it **always on**: on the free plan it goes to sleep when nobody uses it, so the first request after a break is slow.
- Then an **offline-first** mode: lessons and progress saved locally and synced when the connection comes back.
- **iOS and web** – the interface already works there; only the recognition part is missing.
- And **downloading new models from the server**, so I can add signs without publishing a new version of the app.

## Slide 15 – Thank you

Thank you for your attention!

If you'd like, I can show you a **live demo** on the tablet, with a full lesson.
I'm happy to answer any questions.

---

## Possible questions – short answers

**Why Flutter?**
One codebase for Android, iOS and web, compiled to native code, with a good camera plugin.

**Why do you recognise the signs on the phone and not on the server?**
Privacy – the video never leaves the device. It is also faster, it works offline, and
the server doesn't need a GPU.

**Why not TensorFlow Lite?**
It was hard to integrate with the other native plugins. My models are small, so a
simple Dart implementation is fast enough, and a self-test checks it against Keras.

**How did you measure accuracy?**
Always on data the model had never seen: a separate take for static signs, a separate
recording day for signs with motion.

**Why did you replace Firebase?**
Cost per read, little control over the data, and I needed relational data and my own
logic on the server.

**Where does the server run?**
In the cloud: the FastAPI server on Render, the PostgreSQL database on Neon. The app
is built with the server's address, so it works on any network. The free plan sleeps
when idle, so I open the server once a few minutes before a demo to wake it up.

**Does it work on iOS?**
The interface does. The recognition plugin is Android-only for now; that is on the
next-steps slide.

**What is the robotic hand?** *(only if someone asks)*
It is a separate hardware part of my thesis: a Raspberry Pi with five servo motors
that shows the sign physically. It uses the same server, but it is not part of the
mobile app itself.
