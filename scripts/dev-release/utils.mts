import { execa } from 'execa';

async function getCurrentBranch() {
  const response = await execa`git rev-parse --abbrev-ref HEAD`.catch(
    () => null,
  );
  return response?.stdout;
}

async function getRemoteForBranch(branch: string) {
  const response = await execa`git config --get branch.${branch}.remote`.catch(
    () => null,
  );
  return response?.stdout;
}

export async function getRemote() {
  const branch = await getCurrentBranch();
  return branch ? getRemoteForBranch(branch) : null;
}
