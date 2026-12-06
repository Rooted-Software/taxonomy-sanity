import nextConfig from 'eslint-config-next'
import sort from 'eslint-plugin-simple-import-sort'

export default [
  { ignores: ['.next/**', 'out/**', 'next-env.d.ts'] },
  ...nextConfig,
  {
    plugins: { 'simple-import-sort': sort },
    rules: {
      'simple-import-sort/imports': 'warn',
      'simple-import-sort/exports': 'warn',
      'react-hooks/exhaustive-deps': 'error',
      // New compiler diagnostics remain visible in this legacy editor.
      'react-hooks/set-state-in-effect': 'warn',
      'react-hooks/refs': 'warn',
    },
  },
]
