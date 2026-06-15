module.exports = {
  presets: ['module:@react-native/babel-preset'],
  plugins: [
    [
      'module-resolver',
      {
        root: ['./src'],
        extensions: ['.ts', '.tsx', '.js', '.jsx'],
        alias: {'@app': './src'},
      },
    ],
    'react-native-reanimated/plugin', // must be last
  ],
};
