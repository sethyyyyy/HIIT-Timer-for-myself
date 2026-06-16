#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Nov 10 12:22:15 2025

@author: sethwilkinson+ChatGPT
"""    
#Sound source: https://pixabay.com/sound-effects/din-ding-89718/

#TO ADD THE DING FILE
#pyinstaller --onefile --windowed --add-data "ding.mp3:." abs_interval_timer.py
    

# interval_timer.py
import pygame
import time
import os
import sys

# --- SETTINGS ---
ACTIVE_TIME = 30
REST_TIME = 30
ACTIVE_COLOR = (255, 100, 100)
REST_COLOR = (100, 180, 255)
BACKGROUND_COLOR = (20, 20, 20)
WIDTH, HEIGHT = 500, 500
FONT_SIZE = 60

# --- RESOURCE PATH FUNCTION ---
def resource_path(relative_path):
    """Get absolute path to resource, works for dev and PyInstaller."""
    if getattr(sys, 'frozen', False):
        base_path = sys._MEIPASS
    else:
        base_path = os.path.abspath(".")
    return os.path.join(base_path, relative_path)

SOUND_PATH = resource_path("ding.mp3")

# --- INIT ---
pygame.init()
pygame.mixer.init()
sound = pygame.mixer.Sound(SOUND_PATH)

screen = pygame.display.set_mode((WIDTH, HEIGHT))
pygame.display.set_caption("Interval Timer")
font = pygame.font.Font(None, FONT_SIZE)
clock = pygame.time.Clock()

# --- BUTTONS ---
def draw_button(text, rect, active=False):
    color = (100, 255, 100) if active else (150, 150, 150)
    pygame.draw.rect(screen, color, rect, border_radius=10)
    label = pygame.font.Font(None, 36).render(text, True, (0, 0, 0))
    screen.blit(label, (rect.x + (rect.width - label.get_width()) // 2, rect.y + 5))

# --- TIMER DRAW ---
def draw_timer(time_left, total_time, phase_color, label):
    screen.fill(BACKGROUND_COLOR)
    fraction = time_left / total_time
    radius = 180
    center = (WIDTH // 2, HEIGHT // 2)

    pygame.draw.circle(screen, (60, 60, 60), center, radius + 10)
    pygame.draw.circle(screen, phase_color, center, radius, 10)

    end_angle = 360 * (1 - fraction)
    rect = pygame.Rect(center[0] - radius, center[1] - radius, radius * 2, radius * 2)
    pygame.draw.arc(screen, (255, 255, 255), rect, 0, end_angle * 3.1416 / 180, 12)

    label_surface = font.render(label, True, (255, 255, 255))
    time_surface = font.render(f"{int(time_left)}s", True, (255, 255, 255))
    screen.blit(label_surface, (WIDTH // 2 - label_surface.get_width() // 2, HEIGHT // 2 - 150))
    screen.blit(time_surface, (WIDTH // 2 - time_surface.get_width() // 2, HEIGHT // 2 - 25))

    # Buttons
    start_rect = pygame.Rect(120, HEIGHT - 80, 80, 40)
    pause_rect = pygame.Rect(220, HEIGHT - 80, 80, 40)
    quit_rect = pygame.Rect(320, HEIGHT - 80, 80, 40)
    draw_button("Start", start_rect)
    draw_button("Pause", pause_rect)
    draw_button("Quit", quit_rect)

    pygame.display.flip()
    return start_rect, pause_rect, quit_rect

# --- MAIN LOOP ---
def run_interval():
    running = True
    paused = True
    phase_index = 0
    phases = [("ACTIVE", ACTIVE_TIME, ACTIVE_COLOR), ("REST", REST_TIME, REST_COLOR)]
    start_time = None
    total_time = phases[phase_index][1]

    while running:
        label, duration, color = phases[phase_index]

        if not paused and start_time is None:
            start_time = time.time()

        if not paused and start_time is not None:
            elapsed = time.time() - start_time
            if elapsed >= duration:
                sound.play()
                phase_index = (phase_index + 1) % len(phases)
                label, duration, color = phases[phase_index]
                start_time = time.time()
                total_time = duration
                elapsed = 0
            time_left = duration - elapsed
        else:
            time_left = total_time

        start_rect, pause_rect, quit_rect = draw_timer(time_left, total_time, color, label)

        for event in pygame.event.get():
            if event.type == pygame.QUIT:
                running = False
            elif event.type == pygame.MOUSEBUTTONDOWN:
                if start_rect.collidepoint(event.pos):
                    paused = False
                    if start_time is None:
                        start_time = time.time()
                elif pause_rect.collidepoint(event.pos):
                    paused = True
                elif quit_rect.collidepoint(event.pos):
                    running = False

        clock.tick(30)

if __name__ == "__main__":
    run_interval()
    pygame.quit()
    

# import time
# from playsound import playsound

# def countdown_timer(s):
#     while s > 0:
#         print(f"Time remaining: {s} seconds")
#         s -=1