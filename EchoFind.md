# EchoFind

### Design Document

**Version:** Final (Feature-Frozen)
**Target:** Swift Student Challenge App Playground
**Audience:** Blind & low-vision users; Apple SSC judges
**Status:** Concept locked, architecture validated, scope constrained

---

## 1. Purpose & Vision

### 1.1 What EchoFind Is

EchoFind is an **offline, accessibility-first Swift Playground** that helps blind and low-vision users **locate everyday objects in physical space** using:

* on-device computer vision
* spatial audio
* haptic feedback

EchoFind does **not** attempt to describe the world, navigate rooms, or replace human assistance.
It solves **one concrete task**:

> Help the user systematically search for and locate a misplaced object.

---

### 1.2 What EchoFind Is NOT

EchoFind is intentionally **not**:

* a general-purpose AI assistant
* a navigation app
* a scene-description tool
* a social platform
* a cloud-based service

This restraint is deliberate and critical for Swift Student Challenge success.

---

## 2. Problem Definition

### 2.1 The Real Problem

For blind and low-vision users, locating small, movable objects (keys, wallets, bottles, phones) is:

* time-consuming
* cognitively demanding
* often dependent on external help

These objects:

* change location frequently
* are often not tagged with trackers
* are needed immediately

EchoFind addresses **this exact gap**.

---

### 2.2 Why Existing Solutions Fall Short

| Existing Tool       | Limitation                |
| ------------------- | ------------------------- |
| Bluetooth trackers  | Not everything is tagged  |
| General vision apps | Describe, but don’t guide |
| Human assistance    | Reduces independence      |
| Spatial memory      | Breaks when objects move  |

EchoFind focuses on **active guidance**, not passive description.

---

## 3. Target Users

### 3.1 Primary Users

* Blind users
* Low-vision users

### 3.2 Assumptions

* VoiceOver is enabled
* User is comfortable with audio cues
* User prefers minimal interaction over visual UI

---

## 4. Core Experience Principles

These principles govern **every design decision**.

1. **Accessibility-first**
   Audio + haptics are primary, visuals are secondary.

2. **Honesty over intelligence theater**
   The app never claims to see what it can’t.

3. **One task, one loop**
   Find the object. That’s it.

4. **Graceful failure**
   If the object isn’t visible, the app helps anyway.

5. **Offline by default**
   Privacy-preserving, no network dependency.

---

## 5. High-Level User Flow

### 5.1 Entry

* App launches directly into listening state.
* No onboarding screens.

**Voice prompt:**

> “EchoFind. Say what you’re looking for.”

---

### 5.2 Object Request

User says:

* “Find my keys”
* “I lost my wallet”
* “Help me find my phone”

System:

* extracts noun (simple keyword parsing)
* confirms if ambiguous

---

### 5.3 Visual Locate Mode (Primary Mode)

If the object is visible:

* Camera activates
* Vision + Core ML run continuously
* App guides user using audio + haptics

---

### 5.4 Hiding Place Discovery Mode (Fallback Mode)

If object is not detected:

* App infers low confidence
* Switches to guided search
* Helps user check drawers, bags, cabinets
* Automatically resumes vision when containers are opened

---

### 5.5 Success

* Strong haptic confirmation
* Clear spoken message:

> “Found. About one foot ahead.”

Session ends quietly.

---

## 6. System Architecture Overview

EchoFind consists of **six logical subsystems**:

1. UI & Accessibility Layer
2. Speech Input & Intent Resolution
3. Camera & Frame Capture
4. Vision & Object Detection
5. Guidance Feedback Engine
6. Guided Search Logic (Containers)

Each subsystem is modular and testable.

---

## 7. Subsystem Design Details

---

## 7.1 UI & Accessibility Layer

### Purpose

* Provide minimal UI scaffolding
* Support VoiceOver
* Avoid visual dependency

### Design

* SwiftUI-based
* Single main view
* No navigation hierarchy
* No settings menu

### Accessibility

* All interactive elements have VoiceOver labels
* UI state changes announced via speech

---

## 7.2 Speech Input & Intent Resolution

### Purpose

* Capture object request naturally
* Resolve intent reliably offline

### Design

* Uses Apple Speech framework
* Keyword extraction only (no NLP model)
* Confirmation step for ambiguity

### Constraints

* Offline recognition only
* Short phrases only

---

## 7.3 Camera & Frame Capture

### Purpose

* Provide live visual input to Vision pipeline

### Design

* AVFoundation camera session
* Continuous frame capture at reduced rate
* Frames passed to Vision request handler

### Constraints

* Performance-aware (Playgrounds)
* Camera permissions requested once

---

## 7.4 Vision & Object Detection

### Purpose

* Detect objects and containers
* Provide bounding boxes + confidence

### Design

* Vision framework with Core ML model
* Lightweight object detection model
* Classes include:

  * common objects (keys, wallet, phone, bottle)
  * containers (drawer, cabinet, backpack)

### Constraints

* Model must be:

  * <25 MB total zip
  * pre-trained outside Playgrounds
  * manually integrated

---

## 7.5 Guidance Feedback Engine

### Purpose

* Translate visual data into physical guidance

### Inputs

* Object bounding box
* Confidence score
* Frame center

### Outputs

* Audio cues
* Haptic patterns
* Minimal spoken prompts

### Audio Design

* Left/right panning → direction
* Pitch → centering
* Tempo → proximity

### Haptics Design

* Slow pulse → far
* Fast pulse → near
* Strong pulse → success

---

## 7.6 Guided Search Logic (Hiding Places)

### Purpose

* Handle objects not currently visible
* Maintain usefulness without vision

### Trigger

* No confident detection after ~10–15 seconds

### Behavior

* Announces likely invisibility
* Guides user to containers
* Uses same sonar guidance for containers
* Resumes visual detection automatically

### Supported Containers (Limited)

* Drawer
* Cabinet
* Backpack

---

## 8. State Machine (Conceptual)

EchoFind operates as a simple state machine:

```
Idle
 → Listening
   → Visual Locate
     → Success
     → No Detection
       → Guided Search
         → Container Found
           → Visual Locate
```

This simplicity is intentional.

---

## 9. Error Handling & Edge Cases

| Scenario           | Behavior                |
| ------------------ | ----------------------- |
| Speech unclear     | Ask for confirmation    |
| No object detected | Enter Guided Search     |
| Container opened   | Resume visual locate    |
| Repeated failure   | Suggest stopping calmly |

No silent failures. Ever.

---

## 10. Swift Student Challenge Compliance

### Meets All Requirements

* ✅ App Playground (.swiftpm)
* ✅ Offline operation
* ✅ <25 MB total
* ✅ 3-minute experience
* ✅ Single-person project
* ✅ No analytics, no tracking

### Uses Advanced Apple Tech Responsibly

* Vision
* Core ML
* Core Haptics
* AVFoundation
* SwiftUI
* VoiceOver

---

## 11. Scope Freeze (Critical)

### Included

* Object locating
* Container discovery
* Audio + haptics guidance
* Offline operation

### Explicitly Excluded

* Teach Mode
* Cloud AI
* Full open-vocabulary vision
* Navigation / mapping
* Scene description
* Settings menus
* Persistence

This is a **deliberate tradeoff**.

---

## 12. Why This Can Win

EchoFind demonstrates:

* Real problem understanding
* Accessibility-first thinking
* Modern Apple tech literacy
* Honest system design
* Excellent scope judgment

It is:

* small enough to finish
* deep enough to matter
* clear enough to judge
* polished enough to impress

---

## 13. Canonical One-Sentence Description

> **EchoFind is an offline Swift Playground that helps blind and low-vision users locate everyday objects by translating camera-based object detection into intuitive audio and haptic guidance.**

---

## 14. Final Notes

This document is the **source of truth**.

If a feature:

* isn’t here
* violates these principles
* or expands scope

…it does not get built.

---

If you want next, we can:

* convert this into a **judge-facing submission explanation**
* derive a **development task list**
* or design a **3-minute demo walkthrough** that exactly matches this spec

Just tell me what the next step is.
