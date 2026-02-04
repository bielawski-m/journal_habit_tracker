import 'dart:math';

class KernelDensityEstimation {
  double _gaussianKernel(double x) {
    return (exp(pow(-x, 2) / 2)) / sqrt(2 * pi);
  }

  double _standardDeviation(List<int> numList) {
    int numListSum = 0;
    for (int i = 0; i < numList.length; i++) {
      numListSum += numList[i];
    }
    double numListMean = numListSum / numList.length;

    double standardDeviationNumerator = 0;
    for (int i = 0; i < numList.length; i++) {
      standardDeviationNumerator += pow(numList[i] - numListMean, 2);
    }

    return sqrt(standardDeviationNumerator / numList.length);
  }

  double _silvermansRuleOfThumb(double standardDeviation, int n) {
    return (1.06 * standardDeviation * pow(n, -0.2));
  }

  List<int> KDEcalculate(List<int> values) {
    const minutesInAWeek = 10080;
    List<int> KDE = List.filled(minutesInAWeek, 0);

    for (int i = 0; i < values.length; i++) {
      for (int j = 0; j < KDE.length; j++) {}
    }
  }

  // make all into one function that calls private funcoins
}

// https://www.youtube.com/watch?v=6sGOMbC5xdE -> explains the summation very well, making the other one understandable
// incredibly useful - https://towardsdatascience.com/kernel-density-estimation-explained-step-by-step-7cc5b5bc4517/
// plan - list of values for a week (1 week = 10080 min therefore 2016 intervals of 5min in a week)
// this list of values calculated with a gaussian kernel kde
// from this, pick out x (where x is the completions_goal) of the top values (as long as they don't coincide on the same day - split list into 7 separate lists and pick out num 1 peaks for x lists)
// 3am to 3am
