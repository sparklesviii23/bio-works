"""Offline build. Run from this directory using ./run.sh."""

from experiments import challenge, fatigue, readout_control, stages, tissue
from fit import controls, trials
from withdrawal import discriminability, envelopes, forecast, loss_bound


def main():
    challenge()
    chosen = trials()
    controls()
    readout_control()
    tissue()
    stages()
    forecast(chosen)
    envelopes()
    discriminability()
    loss_bound()
    fatigue()


if __name__ == "__main__":
    main()
