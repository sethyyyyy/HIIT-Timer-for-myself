#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Nov 10 13:01:26 2025

@author: sethwilkinson + ChatGPT
"""

#Sound source: https://pixabay.com/sound-effects/din-ding-89718/

#TO ADD THE DING FILE
#pyinstaller --onefile --windowed --add-data "ding.mp3:." workout_timer.py
    
# workout_timer.py
import pygame
import time
import os
import sys

# --- SETTINGS ---
RUN_TIME = 60
REST_TIME = 30
NUM_SETS = 4
EXERCISES_PER_SET = 4

ACTIVE_COLOR = (255, 120, 100)
REST_COLOR = (100, 170, 255)
BACKGROUND_COLOR = (25, 25, 25)
TEXT_COLOR = (255, 255, 255)
WIDTH, HEIGHT = 600, 600
FONT_SIZE = 60

# --- RESOURCE PATH FUNCTION ---
def resource_path(relative_path):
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
pygame.display.set_caption("Workout Interval Timer")
font = pygame.font.Font(None, FONT_SIZE)
clock = pygame.time.Clock()

# --- BUTTONS ---
def draw_button(text, rect):
    color = (180, 180, 180)
    pygame.draw.rect(screen, color, rect, border_radius=10)
    label = pygame.font.Font(None, 36).render(text, True, (0, 0, 0))
    screen.blit(label, (rect.x + (rect.width - label.get_width()) // 2, rect.y + 5))

# --- TIMER DRAW ---
def draw_timer(time_left, total_time, phase_color, label, set_num, ex_num):
    screen.fill(BACKGROUND_COLOR)
    center = (WIDTH // 2, HEIGHT // 2)
    radius = 180

    pygame.draw.circle(screen, (60, 60, 60), center, radius + 10)
    pygame.draw.circle(screen, phase_color, center, radius, 10)

    fraction = time_left / total_time
    end_angle = 360 * (1 - fraction)
    rect = pygame.Rect(center[0] - radius, center[1] - radius, radius * 2, radius * 2)
    pygame.draw.arc(screen, (255, 255, 255), rect, 0, end_angle * 3.1416 / 180, 12)

    # Text overlays
    label_surface = font.render(label, True, TEXT_COLOR)
    time_surface = font.render(f"{int(time_left)}s", True, TEXT_COLOR)
    set_surface = font.render(f"Set {set_num}/{NUM_SETS}", True, TEXT_COLOR)
    ex_surface = font.render(f"Exercise {ex_num}/{EXERCISES_PER_SET}", True, TEXT_COLOR)
    screen.blit(label_surface, (WIDTH // 2 - label_surface.get_width() // 2, HEIGHT // 2 - 150))
    screen.blit(time_surface, (WIDTH // 2 - time_surface.get_width() // 2, HEIGHT // 2 - 25))
    screen.blit(set_surface, (WIDTH // 2 - set_surface.get_width() // 2, HEIGHT // 2 + 80))
    screen.blit(ex_surface, (WIDTH // 2 - ex_surface.get_width() // 2, HEIGHT // 2 + 140))

    # Buttons
    start_rect = pygame.Rect(140, HEIGHT - 80, 100, 40)
    pause_rect = pygame.Rect(260, HEIGHT - 80, 100, 40)
    quit_rect = pygame.Rect(380, HEIGHT - 80, 100, 40)
    draw_button("Start", start_rect)
    draw_button("Pause", pause_rect)
    draw_button("Quit", quit_rect)

    pygame.display.flip()
    return start_rect, pause_rect, quit_rect

# --- MAIN LOOP ---
def run_workout():
    running = True
    paused = True
    set_num, ex_num = 1, 1
    phase = "WORK"
    duration = RUN_TIME
    color = ACTIVE_COLOR
    start_time = None

    while running:
        if not paused and start_time is None:
            start_time = time.time()

        if not paused and start_time is not None:
            elapsed = time.time() - start_time
            if elapsed >= duration:
                sound.play()
                if phase == "WORK":
                    phase, duration, color = "REST", REST_TIME, REST_COLOR
                else:
                    phase, duration, color = "WORK", RUN_TIME, ACTIVE_COLOR
                    ex_num += 1
                    if ex_num > EXERCISES_PER_SET:
                        ex_num = 1
                        set_num += 1
                        if set_num > NUM_SETS:
                            running = False
                            break
                start_time = time.time()
                elapsed = 0
            time_left = duration - elapsed
        else:
            time_left = duration

        start_rect, pause_rect, quit_rect = draw_timer(time_left, duration, color, phase, set_num, ex_num)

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

    screen.fill(BACKGROUND_COLOR)
    done_text = font.render("Workout Complete!", True, (255, 255, 100))
    screen.blit(done_text, (WIDTH // 2 - done_text.get_width() // 2, HEIGHT // 2 - 30))
    pygame.display.flip()
    sound.play()
    time.sleep(3)

if __name__ == "__main__":
    run_workout()
    pygame.quit()